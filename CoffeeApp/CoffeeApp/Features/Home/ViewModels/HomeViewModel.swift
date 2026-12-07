import SwiftUI
import Combine

// The data for the Home screen.
class HomeViewModel: ObservableObject {
    @Published var summary = HomeSummary(cupsCollected: 4, cupsForFreeDrink: 6, usualProductId: "iced-latte")

    // the user's favourite drink (shown in the "your usual" card)
    func usualProduct(in products: [Product]) -> Product? {
        return products.first { $0.id == summary.usualProductId }
    }

    // the cards in "you may also like"
    func suggestions(in products: [Product]) -> [Product] {
        let ids = ["cappuccino", "iced-latte", "iced-mocha", "croissant", "cookie"]
        return ids.compactMap { id in products.first { $0.id == id } }
    }
}
