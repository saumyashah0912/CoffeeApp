import SwiftUI

// Shows the picture of a product.
// If the product has an imageUrl we load that. Otherwise (or while it loads, or if it fails)
// we show the sticker in Assets.xcassets named after the productId, for example "cappuccino".
struct DrinkSticker: View {
    var productId: String
    var imageUrl: String? = nil

    var body: some View {
        if let imageUrl = imageUrl, let url = URL(string: imageUrl) {
            AsyncImage(url: url) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFit()
                } else {
                    localSticker
                }
            }
        } else {
            localSticker
        }
    }

    var localSticker: some View {
        Image(productId)
            .resizable()
            .scaledToFit()
    }
}
