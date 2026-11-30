import Foundation

// The numbers shown in the two small cards on the Home screen.
// For now these are fixed example values.
// Later we can calculate them from the user's real orders.
struct HomeSummary {
    var cupsCollected: Int
    var cupsForFreeDrink: Int
    var usualProductId: String

    var cupsLeft: Int {
        return cupsForFreeDrink - cupsCollected
    }
}
