import Foundation

// One row of the "orders" table. The database fills in every number
// (order number, discount, tax, total and the delivery time), the app only shows them.
struct Order: Decodable, Identifiable {
    var id: UUID
    var orderNumber: Int
    var status: String              // "ordered" or "delivered"
    var subtotal: Int
    var couponCode: String?
    var discount: Int
    var tax: Int
    var total: Int
    var placedAt: Date
    var deliveryMinutes: Int
    var deliverAt: Date?
    var deliveredAt: Date?

    // The items of the order. They live in the "cart_items" table, so we add them
    // after loading the order. They are not part of the orders row.
    var items: [CartItem] = []

    // The coupon code the app sent when placing the order (not stored in the database).
    // If this is set but couponCode is nil, the database did not accept the coupon.
    var couponRequested: String? = nil

    // Swift uses camelCase, the database columns use snake_case
    enum CodingKeys: String, CodingKey {
        case id, status, subtotal, discount, tax, total
        case orderNumber = "order_number"
        case couponCode = "coupon_code"
        case placedAt = "placed_at"
        case deliveryMinutes = "delivery_minutes"
        case deliverAt = "deliver_at"
        case deliveredAt = "delivered_at"
    }

    var isDelivered: Bool {
        return status == "delivered"
    }

    // Shown next to the order in lists
    var statusText: String {
        return isDelivered ? "Delivered" : "On the way"
    }
}
