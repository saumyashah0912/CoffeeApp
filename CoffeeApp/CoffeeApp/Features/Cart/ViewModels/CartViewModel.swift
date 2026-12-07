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

    // The game can be played once per order. It is locked after a play and unlocked
    // when an order is placed. Saved on the phone so closing the app doesn't reset it.
    private static let gamePlayedKey = "beanTossPlayedSinceLastOrder"
    @Published var hasPlayedGame = UserDefaults.standard.bool(forKey: CartViewModel.gamePlayedKey) {
        didSet { UserDefaults.standard.set(hasPlayedGame, forKey: CartViewModel.gamePlayedKey) }
    }
    private var isPlacingOrder = false

    // The coupon won in the game. It is kept until the order is placed, so the customer can
    // remove it from the cart and apply it again. Saved on the phone like hasPlayedGame.
    private static let wonCouponKey = "beanTossWonCoupon"
    @Published var wonCoupon: Coupon? {
        didSet { UserDefaults.standard.set(wonCoupon?.code, forKey: CartViewModel.wonCouponKey) }
    }

    init() {
        // coming back to the app: a won coupon is applied again
        if let code = UserDefaults.standard.string(forKey: CartViewModel.wonCouponKey),
           let coupon = Coupon.gameCoupon(code: code) {
            wonCoupon = coupon
            appliedCoupon = coupon
        }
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
    var discount: Int {
        guard let coupon = appliedCoupon else { return 0 }
        if subtotal < coupon.minimumOrder { return 0 }
        if coupon.percentOff > 0 {
            return Int((Double(subtotal) * Double(coupon.percentOff) / 100).rounded())
        }
        return coupon.flatOff
    }

    var hasDiscount: Bool {
        return discount > 0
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
        errorMessage = ""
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

    // A coupon won in the game
    func applyGameCoupon(_ coupon: Coupon) {
        wonCoupon = coupon
        appliedCoupon = coupon
    }

    // Takes the coupon off the cart. The customer still owns it (wonCoupon) until they order.
    func removeCoupon() {
        appliedCoupon = nil
    }

    // Puts the won coupon back on the cart
    func reapplyWonCoupon() {
        appliedCoupon = wonCoupon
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

        do {
            var order: Order = try await supabase
                .rpc("place_order", params: PlaceOrderParams(couponCode: appliedCoupon?.code))
                .execute()
                .value

            order.items = items         // the lines that were just bought
            items = []
            appliedCoupon = nil
            wonCoupon = nil             // the coupon is used up
            hasPlayedGame = false       // an order was placed, so the game is unlocked again
            return order
        } catch {
            errorMessage = error.friendlyMessage
            print("place_order error: \(error)")
            return nil
        }
    }
}
