import Foundation

// One line in the cart, for example "2 x Cappuccino (Medium)".
struct CartItem: Identifiable {
    let id = UUID()
    let product: Product
    var size: String
    var milk: String?               // nil for snacks and drinks without a milk choice
    var addOns: [AddOn]
    var quantity: Int
    var unitPrice: Int              // price of one, including size and add-ons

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
            parts.append(addOns.map { $0.name }.joined(separator: ", "))
        }
        return parts.joined(separator: " · ")
    }
}
