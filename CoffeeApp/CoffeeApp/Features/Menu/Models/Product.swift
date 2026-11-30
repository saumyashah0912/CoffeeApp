import Foundation

// One item on the menu (a drink or a snack).
// "id" is also the name of its sticker image in Assets.xcassets.
struct Product: Identifiable {
    let id: String
    let name: String
    let tagline: String
    let description: String
    let category: String        // Hot, Iced, Cold brew or Snacks
    let price: Int              // in rupees, for the smallest size
    let rating: Double
    let tileColorHex: String    // background colour of the product card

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

    // Snacks have one price. Drinks cost more for bigger sizes.
    func finalPrice(for size: ProductSize) -> Int {
        if isDrink {
            return price + size.extraPrice
        }
        return price
    }

    // Look up a product by its id, for example "cappuccino"
    static func find(_ id: String) -> Product? {
        return all.first { $0.id == id }
    }

    // All the products. Later we can load these from Supabase instead.
    static let all: [Product] = [
        Product(id: "cappuccino", name: "Cappuccino", tagline: "Espresso & foam",
                description: "Double espresso under a thick cap of steamed milk foam. Classic, balanced and creamy.",
                category: "Hot", price: 319, rating: 4.9, tileColorHex: "FFE066"),
        Product(id: "americano", name: "Americano", tagline: "Bold & clean",
                description: "Espresso topped up with hot water. A bold, clean cup with a light crema.",
                category: "Hot", price: 259, rating: 4.7, tileColorHex: "FFC4A8"),
        Product(id: "iced-latte", name: "Iced latte", tagline: "Milk over ice",
                description: "Espresso poured over cold milk and ice. Smooth, mellow and easy to sip.",
                category: "Iced", price: 349, rating: 4.8, tileColorHex: "BFF2CF"),
        Product(id: "cold-brew", name: "Cold brew", tagline: "Slow steeped",
                description: "Coarse grounds steeped slowly for hours. Low acidity and naturally sweet, served over ice.",
                category: "Cold brew", price: 299, rating: 4.8, tileColorHex: "D8C8FF"),
        Product(id: "iced-mocha", name: "Iced mocha", tagline: "Choc, cream & espresso",
                description: "Espresso, chocolate and cold milk over ice, finished with whipped cream.",
                category: "Iced", price: 379, rating: 4.9, tileColorHex: "FFCFE0"),
        Product(id: "croissant", name: "Butter croissant", tagline: "Flaky & warm",
                description: "Buttery laminated pastry baked through the morning. Flaky outside, soft inside.",
                category: "Snacks", price: 189, rating: 4.8, tileColorHex: "E4FB8E"),
        Product(id: "cookie", name: "Choco cookie", tagline: "Gooey chips",
                description: "Chewy cookie loaded with dark chocolate chunks and still gooey in the middle.",
                category: "Snacks", price: 129, rating: 4.7, tileColorHex: "FFC4A8"),
        Product(id: "muffin", name: "Blueberry muffin", tagline: "Baked this morning",
                description: "Soft vanilla muffin packed with blueberries under a golden crown.",
                category: "Snacks", price: 169, rating: 4.6, tileColorHex: "D8C8FF"),
        Product(id: "donut", name: "Sprinkle donut", tagline: "Pink glaze",
                description: "Ring donut with a pink strawberry glaze and rainbow sprinkles.",
                category: "Snacks", price: 149, rating: 4.7, tileColorHex: "BFF2CF")
    ]
}

// Drink sizes. "extraPrice" is added to the drink's base price.
struct ProductSize {
    let name: String
    let extraPrice: Int
    let volume: String

    static let all = [
        ProductSize(name: "Small", extraPrice: 0, volume: "240 ml"),
        ProductSize(name: "Medium", extraPrice: 30, volume: "350 ml"),
        ProductSize(name: "Large", extraPrice: 60, volume: "470 ml")
    ]
}

// An extra the customer can tick on a drink, for example "Extra cocoa +₹20".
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
