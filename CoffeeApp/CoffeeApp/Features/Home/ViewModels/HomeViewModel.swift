import SwiftUI
import Combine

// The data for the Home screen.
class HomeViewModel: ObservableObject {
    @Published var summary = HomeSummary(cupsCollected: 4, cupsForFreeDrink: 6, usualProductId: "iced-latte")

    // the user's favourite drink (shown in the "your usual" card)
    var usualProduct: Product? {
        return Product.find(summary.usualProductId)
    }

    // the cards in "you may also like"
    var suggestions: [Product] {
        let ids = ["cappuccino", "iced-latte", "iced-mocha", "croissant", "cookie"]
        return ids.compactMap { Product.find($0) }
    }
}
