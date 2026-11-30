import SwiftUI
import Combine
import Supabase

// Everything about the cart: adding items, coupons, totals and placing the order.
// One CartViewModel is shared by the whole app (see CoffeeApp.swift).
@MainActor
class CartViewModel: ObservableObject {
    @Published var items: [CartItem] = []
    @Published var appliedCoupon: Coupon?
    @Published var couponError = ""
    @Published var errorMessage = ""
    private var isPlacingOrder = false

    // MARK: - Totals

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

    // The biggest saving any coupon would give on this cart (for the "save up to" hint)
    var bestSaving: Int {
        let savings = Coupon.all.filter { subtotal >= $0.minimumOrder }.map { coupon in
            coupon.percentOff > 0
                ? Int((Double(subtotal) * Double(coupon.percentOff) / 100).rounded())
                : coupon.flatOff
        }
        return savings.max() ?? 0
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

    // MARK: - Changing the cart

    // Quick add (the + buttons) uses the smallest size and the regular milk.
    // The product screen passes the customer's own choices.
    func add(product: Product, size: ProductSize? = nil, milk: String? = nil,
             addOns: [AddOn] = [], quantity: Int = 1) {
        let size = size ?? ProductSize.all[0]
        let chosenMilk = product.supportsMilk ? (milk ?? MilkOption.all[0]) : nil
        let chosenAddOns = product.isDrink ? addOns : []

        // same product with the same choices already in the cart? then just add more
        if let index = items.firstIndex(where: {
            $0.product.id == product.id && $0.size == size.name && $0.milk == chosenMilk && Set($0.addOns) == Set(chosenAddOns)
        }) {
            items[index].quantity = min(9, items[index].quantity + quantity)
        } else {
            let extras = chosenAddOns.reduce(0) { $0 + $1.price }
            let newItem = CartItem(product: product, size: size.name, milk: chosenMilk, addOns: chosenAddOns,
                                   quantity: min(9, quantity), unitPrice: product.finalPrice(for: size) + extras)
            items.append(newItem)
        }
    }

    func increase(_ item: CartItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].quantity = min(9, items[index].quantity + 1)
        }
    }

    func decrease(_ item: CartItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].quantity = max(1, items[index].quantity - 1)
        }
    }

    func remove(_ item: CartItem) {
        items.removeAll { $0.id == item.id }
    }

    // MARK: - Coupons

    // Returns true if the code was accepted
    func applyCoupon(code: String) -> Bool {
        let typed = code.trimmingCharacters(in: .whitespaces).uppercased()

        guard let coupon = Coupon.all.first(where: { $0.code == typed }) else {
            couponError = "That code doesn't exist."
            return false
        }
        if subtotal < coupon.minimumOrder {
            couponError = "Add ₹\(coupon.minimumOrder - subtotal) more to use \(coupon.code)."
            return false
        }
        appliedCoupon = coupon
        couponError = ""
        return true
    }

    func removeCoupon() {
        appliedCoupon = nil
    }

    // MARK: - Placing the order

    // Saves the order in Supabase. Returns the saved order, or nil if it failed.
    func placeOrder(userId: UUID) async -> Order? {
        // ignore a second slide while the first order is still being saved
        if isPlacingOrder { return nil }
        isPlacingOrder = true
        defer { isPlacingOrder = false }
        errorMessage = ""

        // turn cart items into the simple items we store
        let orderItems = items.map { item -> OrderItem in
            // everything after the size, for example "Regular milk · Extra cocoa"
            let details = item.detailText.components(separatedBy: " · ").dropFirst().joined(separator: " · ")
            return OrderItem(productId: item.product.id, name: item.product.name, size: item.size,
                             quantity: item.quantity, price: item.unitPrice, details: details.isEmpty ? nil : details)
        }
        let newOrder = Order(id: UUID(), userId: userId, items: orderItems, total: total)

        do {
            // insert the order, then ask Supabase to send it back (it adds the order number)
            let savedOrder: Order = try await supabase
                .from("orders")
                .insert(newOrder)
                .select()
                .single()
                .execute()
                .value

            items = []
            appliedCoupon = nil
            return savedOrder
        } catch {
            errorMessage = "We couldn't place your order. Please try again."
            print("placeOrder error: \(error)")
            return nil
        }
    }
}
