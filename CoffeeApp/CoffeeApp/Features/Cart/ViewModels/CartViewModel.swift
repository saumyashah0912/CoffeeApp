import SwiftUI
import Combine
import Supabase

// What we send to the database when adding something to the cart.
// The database works out the price. Empty values (nil) are left out so the database uses its defaults.
struct AddToCartParams: Encodable {
    let productId: String
    let size: String
    let milk: String?
    let addOns: [String]
    let quantity: Int

    enum CodingKeys: String, CodingKey {
        case productId = "p_product_id"
        case size = "p_size"
        case milk = "p_milk"
        case addOns = "p_add_ons"
        case quantity = "p_quantity"
    }
}

// What we send when placing the order: the coupon code, or null when there is none.
struct PlaceOrderParams: Encodable {
    let couponCode: String?

    enum CodingKeys: String, CodingKey {
        case couponCode = "p_coupon_code"
    }

    // encode a real "null" (not a missing key) when there is no coupon
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(couponCode, forKey: .couponCode)
    }
}

// Everything about the cart: the lines (stored in Supabase), the coupon, the totals
// and placing the order. One CartViewModel is shared by the whole app (see CoffeeApp.swift).
@MainActor
class CartViewModel: ObservableObject {
    @Published var items: [CartItem] = []
    @Published var appliedCoupon: Coupon?
    @Published var errorMessage = ""

    private var isPlacingOrder = false

    // MARK: - The Bean Toss game
    // The database is the boss here. When a game ends we record the score with record_game_result,
    // and the database answers with the coupon the player earned. One open play per order.

    // This order's open play (nil = not played yet). The coupon you won comes from it.
    @Published var gameResult: GameResult?
    // Shown on the result screen if the score could not be saved
    @Published var gameError = ""

    // The game was started but its result is not saved yet. Remembered on the phone, so quitting
    // or force-quitting in the middle of a game still uses up the play (see loadOpenGame).
    private static let gameStartedKey = "beanTossGameStarted"
    @Published var gameStarted = UserDefaults.standard.bool(forKey: CartViewModel.gameStartedKey) {
        didSet { UserDefaults.standard.set(gameStarted, forKey: CartViewModel.gameStartedKey) }
    }
    private var isRecordingGame = false

    // Already played for this order? Then the game is locked until an order is placed.
    var hasPlayedGame: Bool {
        return gameResult != nil || gameStarted
    }

    // The coupon this play earned. It stays available until the order is placed, so the
    // customer can remove it from the cart and apply it again.
    var wonCoupon: Coupon? {
        return gameResult?.coupon
    }

    // MARK: - Totals
    // These are only a preview for the cart screen. When the order is placed,
    // the database works out the real subtotal, discount, tax and total.

    var itemCount: Int {
        return items.reduce(0) { $0 + $1.quantity }
    }

    var subtotal: Int {
        return items.reduce(0) { $0 + $1.total }
    }

    // money taken off by the coupon (0 if there is no coupon)
    var couponDiscount: Int {
        // only 1 discount at a time: the free coffee reward pauses coupons
        if isFreeCoffeeOrder { return 0 }
        guard let coupon = appliedCoupon else { return 0 }
        if subtotal < coupon.minimumOrder { return 0 }
        if coupon.percentOff > 0 {
            return Int((Double(subtotal) * Double(coupon.percentOff) / 100).rounded())
        }
        return coupon.flatOff
    }

    // Coupon plus the free coffee, never more than the subtotal
    var discount: Int {
        return min(subtotal, couponDiscount + freeCoffeeDiscount)
    }

    var hasCouponDiscount: Bool {
        return couponDiscount > 0
    }

    var hasDiscount: Bool {
        return discount > 0
    }

    // MARK: - Cup streak
    // Every order adds a cup. After 6 cups a free coffee is unlocked. The next order gets the
    // cheapest drink in the cart for free, and then the streak starts again at 0.
    // So one round is 7 orders: 6 to earn the reward and the 7th one that uses it.

    static let cupsForFreeCoffee = 6

    // Orders placed so far (read from the database, +1 each time an order is placed)
    @Published var ordersPlaced = 0

    // cups collected towards the free coffee (0 to 6)
    var cupsCollected: Int {
        return ordersPlaced % (CartViewModel.cupsForFreeCoffee + 1)
    }

    // 6 cups are collected: the order being placed now gets the free coffee
    var isFreeCoffeeOrder: Bool {
        return cupsCollected == CartViewModel.cupsForFreeCoffee
    }

    // The cheapest drink in the cart is free (one cup). 0 when no free coffee is unlocked.
    var freeCoffeeDiscount: Int {
        guard isFreeCoffeeOrder else { return 0 }
        return items.filter { $0.product.isDrink }.map { $0.unitPrice }.min() ?? 0
    }

    var hasFreeCoffee: Bool {
        return freeCoffeeDiscount > 0
    }

    // Counts this customer's orders (the database only lets them see their own).
    func loadOrderCount() async {
        do {
            let response = try await supabase
                .from("orders")
                .select("id", head: true, count: .exact)
                .execute()
            ordersPlaced = response.count ?? ordersPlaced
        } catch {
            print("load order count error: \(error)")
        }
    }

    // 5% GST
    var tax: Int {
        return Int((Double(subtotal - discount) * 0.05).rounded())
    }

    var total: Int {
        return subtotal - discount + tax
    }

    // MARK: - Loading the cart

    // Reads the open cart lines (the ones not bought yet) from Supabase.
    func load() async {
        do {
            items = try await supabase
                .from("cart_items")
                .select("*, products(*)")
                .filter("order_id", operator: "is", value: "null")
                .order("created_at", ascending: true)
                .execute()
                .value
        } catch {
            errorMessage = error.friendlyMessage
            print("load cart error: \(error)")
        }
    }

    // Forget everything on this phone, used when someone logs out.
    func clear() {
        items = []
        appliedCoupon = nil
        gameResult = nil
        gameStarted = false
        gameError = ""
        errorMessage = ""
        ordersPlaced = 0
    }

    // MARK: - Changing the cart

    // Quick add (the + buttons) uses the smallest size and the regular milk.
    // The product screen passes the customer's own choices.
    func add(product: Product, size: ProductSize? = nil, milk: String? = nil,
             addOns: [AddOn] = [], quantity: Int = 1) {
        Task {
            await addToCart(product: product, size: size, milk: milk, addOns: addOns, quantity: quantity)
        }
    }

    // Same as add, but you can wait for it to finish.
    func addToCart(product: Product, size: ProductSize? = nil, milk: String? = nil,
                   addOns: [AddOn] = [], quantity: Int = 1) async {
        let size = size ?? ProductSize.all[0]
        let params = AddToCartParams(
            productId: product.id,
            size: product.isDrink ? size.name : "One size",
            milk: product.supportsMilk ? (milk ?? MilkOption.all[0]) : nil,
            addOns: product.isDrink ? addOns.map { $0.name }.sorted() : [],
            quantity: min(9, max(1, quantity)))

        do {
            try await supabase.rpc("add_to_cart", params: params).execute()
            errorMessage = ""
            await load()
        } catch {
            errorMessage = error.friendlyMessage
            print("add_to_cart error: \(error)")
        }
    }

    func increase(_ item: CartItem) {
        setQuantity(of: item, to: min(9, item.quantity + 1))
    }

    func decrease(_ item: CartItem) {
        setQuantity(of: item, to: max(1, item.quantity - 1))
    }

    // Shows the new number straight away, then saves it. If saving fails we reload the real cart.
    private func setQuantity(of item: CartItem, to quantity: Int) {
        guard quantity != item.quantity,
              let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].quantity = quantity

        Task {
            do {
                try await supabase
                    .from("cart_items")
                    .update(["quantity": quantity])
                    .eq("id", value: item.id.uuidString)
                    .execute()
            } catch {
                errorMessage = error.friendlyMessage
                print("update quantity error: \(error)")
                await load()
            }
        }
    }

    func remove(_ item: CartItem) {
        items.removeAll { $0.id == item.id }

        Task {
            do {
                try await supabase
                    .from("cart_items")
                    .delete()
                    .eq("id", value: item.id.uuidString)
                    .execute()
            } catch {
                errorMessage = error.friendlyMessage
                print("remove item error: \(error)")
                await load()
            }
        }
    }

    // MARK: - Coupons

    // Takes the coupon off the cart. The customer still owns it (wonCoupon) until they order.
    func removeCoupon() {
        appliedCoupon = nil
    }

    // Puts the won coupon back on the cart
    func reapplyWonCoupon() {
        appliedCoupon = wonCoupon
    }

    // MARK: - Recording the game

    // Called when the game ends. The database works out the coupon from the score.
    // Afterwards gameResult holds the play, and the coupon (if any) is applied to the cart.
    func recordGameResult(score: Int) async {
        isRecordingGame = true
        defer { isRecordingGame = false }
        gameError = ""

        do {
            let result: GameResult = try await supabase
                .rpc("record_game_result", params: ["p_score": score])
                .execute()
                .value
            showOpenGame(result)
        } catch {
            print("record_game_result error: \(error)")
            // Most likely "You have already played...": then the saved play is the real one.
            if let saved = try? await fetchOpenGame() {
                showOpenGame(saved)
            } else {
                gameError = error.friendlyMessage
            }
        }
    }

    // Reads this order's open play (the row in game_rewards that has no order yet).
    // Run when the app starts, when the cart screen opens and when the game screen closes.
    func loadOpenGame() async {
        if isRecordingGame { return }       // a result is being saved right now

        do {
            if let open = try await fetchOpenGame() {
                showOpenGame(open)
            } else if gameStarted {
                // A game was started but never finished (the player quit). The play is used up,
                // so save it with a score of 0.
                await recordGameResult(score: 0)
            } else {
                gameResult = nil
            }
        } catch {
            print("load open game error: \(error)")
        }
    }

    // The newest play that has not been used by an order yet (nil if there is none)
    private func fetchOpenGame() async throws -> GameResult? {
        let plays: [GameResult] = try await supabase
            .from("game_rewards")
            .select()
            .filter("order_id", operator: "is", value: "null")
            .order("created_at", ascending: false)
            .limit(1)
            .execute()
            .value
        return plays.first
    }

    // Remembers the play and puts its coupon on the cart (only the first time we see this play,
    // so a coupon the customer removed does not jump back by itself).
    private func showOpenGame(_ result: GameResult) {
        let isNewPlay = gameResult?.id != result.id
        gameResult = result
        gameStarted = false
        gameError = ""
        if isNewPlay {
            appliedCoupon = result.coupon
        }
    }

    // MARK: - Placing the order

    // Asks the database to place the order. It attaches the cart lines to a new order and
    // works out the discount, tax, total and delivery time. Returns the order, or nil if it failed
    // (then the cart stays exactly as it was).
    func placeOrder() async -> Order? {
        // ignore a second slide while the first order is still being saved
        if isPlacingOrder { return nil }
        isPlacingOrder = true
        defer { isPlacingOrder = false }
        errorMessage = ""

        // the coupon code we send (nil when there is none). The database only accepts a BEAN
        // code if the open play earned exactly that code, otherwise the discount is 0.
        // (nothing is sent on a free-coffee order, only 1 discount can be used at a time)
        let isFreeOrder = isFreeCoffeeOrder
        let sentCode = isFreeOrder ? nil : appliedCoupon?.code

        do {
            var order: Order = try await supabase
                .rpc("place_order", params: PlaceOrderParams(couponCode: sentCode))
                .execute()
                .value

            order.items = items         // the lines that were just bought
            order.couponRequested = sentCode
            items = []
            appliedCoupon = nil
            ordersPlaced += 1           // one more cup on the streak (after the free-coffee order it is back to 0)
            if !isFreeOrder {
                gameResult = nil        // placing an order closes the open play,
                gameStarted = false     // so the game can be played again
            }                           // (a free-coffee order leaves a won coupon for the next order)
            return order
        } catch {
            errorMessage = error.friendlyMessage
            print("place_order error: \(error)")
            return nil
        }
    }
}
