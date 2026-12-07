import Foundation

// One item on the menu (a drink or a snack). Loaded from the "products" table in Supabase.
// "id" is also the name of its sticker image in Assets.xcassets (used when imageUrl is empty).
struct Product: Identifiable, Codable {
    let id: String
    let name: String
    let tagline: String
    let description: String
    let category: String        // Hot, Iced, Cold brew or Snacks
    let price: Int              // in rupees, for the smallest size
    let sizePrices: [String: Int]?   // extra rupees per size, for example ["Medium": 30]. nil for snacks
    let rating: Double
    let tileColorHex: String    // background colour of the product card
    let imageUrl: String?       // if set, shown instead of the local sticker
    let isAvailable: Bool
    let sortOrder: Int

    // Swift uses camelCase, the database columns use snake_case
    enum CodingKeys: String, CodingKey {
        case id, name, tagline, description, category, price, rating
        case sizePrices = "size_prices"
        case tileColorHex = "tile_color"
        case imageUrl = "image_url"
        case isAvailable = "is_available"
        case sortOrder = "sort_order"
    }

    var isDrink: Bool {
        return category != "Snacks"
    }

    // Only the milky drinks let you pick a milk
    var supportsMilk: Bool {
        return ["cappuccino", "iced-latte", "iced-mocha"].contains(id)
    }

    // Shown in the cart instead of a milk, for drinks that have no milk choice
    var servingNote: String? {
        return id == "cold-brew" ? "Slow steeped, over ice" : nil
    }

    // Snacks have one price. Drinks cost price + the extra for their size (0 if the size is missing).
    // This is only for showing the price on screen. The database sets the real price.
    func finalPrice(for size: ProductSize) -> Int {
        if isDrink {
            return price + (sizePrices?[size.name] ?? 0)
        }
        return price
    }
}

// Drink sizes. The extra price for each size comes from the product (see sizePrices).
struct ProductSize {
    let name: String
    let volume: String

    static let all = [
        ProductSize(name: "Small", volume: "240 ml"),
        ProductSize(name: "Medium", volume: "350 ml"),
        ProductSize(name: "Large", volume: "470 ml")
    ]
}

// An extra the customer can tick on a drink, for example "Extra cocoa +₹20".
// The names and prices match the "add_ons" table. The database does the real pricing.
struct AddOn: Identifiable, Hashable {
    let name: String
    let price: Int

    var id: String {
        return name
    }

    static let all = [
        AddOn(name: "Vanilla syrup", price: 30),
        AddOn(name: "Extra cocoa", price: 20),
        AddOn(name: "Brown sugar", price: 10),
        AddOn(name: "Cinnamon", price: 10),
        AddOn(name: "Hazelnut", price: 30)
    ]
}

// The milk choices on the product screen. The first one is the default.
enum MilkOption {
    static let all = ["Regular", "Oat", "Almond", "Soy"]
}
