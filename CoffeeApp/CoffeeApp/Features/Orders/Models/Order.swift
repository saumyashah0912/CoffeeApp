import Foundation

// One product inside an order. Saved as JSON in the "items" column.
struct OrderItem: Codable {
    var productId: String
    var name: String
    var size: String
    var quantity: Int
    var price: Int              // price of one
    var details: String? = nil  // milk and add-ons, for example "Regular milk · Extra cocoa"

    // Swift uses productId, the database column is product_id
    enum CodingKeys: String, CodingKey {
        case productId = "product_id"
        case name, size, quantity, price, details
    }
}

// One row of the "orders" table.
// orderNumber and createdAt are filled in by Supabase, so they start empty.
struct Order: Codable, Identifiable {
    var id: UUID
    var userId: UUID
    var items: [OrderItem]
    var total: Int
    var orderNumber: Int? = nil
    var createdAt: Date? = nil

    // Swift uses userId, the database column is user_id
    enum CodingKeys: String, CodingKey {
        case id, items, total
        case userId = "user_id"
        case orderNumber = "order_number"
        case createdAt = "created_at"
    }
}
