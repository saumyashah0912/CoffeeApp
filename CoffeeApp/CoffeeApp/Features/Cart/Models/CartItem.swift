import Foundation

// One line from the "cart_items" table, for example "2 x Cappuccino (Medium)".
// It is also used for the items of a placed order (then orderId is set).
// The product comes with it because we ask Supabase for "*, products(*)".
struct CartItem: Identifiable, Decodable {
    let id: UUID
    let productId: String
    var size: String                // Small, Medium, Large, or "One size" for snacks
    var milk: String?               // nil for snacks and drinks without a milk choice
    var addOns: [String]            // names of the chosen add-ons
    var quantity: Int
    var unitPrice: Int              // price of one, set by the database
    var orderId: UUID?              // nil while the line is still in the cart
    let product: Product

    // Swift uses camelCase, the database columns use snake_case
    enum CodingKeys: String, CodingKey {
        case id, size, milk, quantity
        case productId = "product_id"
        case addOns = "add_ons"
        case unitPrice = "unit_price"
        case orderId = "order_id"
        case product = "products"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        productId = try container.decode(String.self, forKey: .productId)
        size = try container.decode(String.self, forKey: .size)
        milk = try container.decodeIfPresent(String.self, forKey: .milk)
        addOns = try container.decodeIfPresent([String].self, forKey: .addOns) ?? []
        quantity = try container.decode(Int.self, forKey: .quantity)
        unitPrice = try container.decode(Int.self, forKey: .unitPrice)
        orderId = try container.decodeIfPresent(UUID.self, forKey: .orderId)
        product = try container.decode(Product.self, forKey: .product)
    }

    var total: Int {
        return unitPrice * quantity
    }

    // The small grey line under the name, for example
    // "Medium · Regular milk · Extra cocoa, Cinnamon". Empty for snacks.
    var detailText: String {
        guard product.isDrink else { return "" }

        var parts = [size]
        if let milk = milk {
            parts.append("\(milk) milk")
        } else if let note = product.servingNote {
            parts.append(note)
        }
        if !addOns.isEmpty {
            parts.append(addOns.joined(separator: ", "))
        }
        return parts.joined(separator: " · ")
    }
}
