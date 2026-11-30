import SwiftUI

// Shows the sticker picture of a product.
// productId is the name of the image in Assets.xcassets, for example "cappuccino".
struct DrinkSticker: View {
    var productId: String

    var body: some View {
        Image(productId)
            .resizable()
            .scaledToFit()
    }
}
