import SwiftUI

// A product card, used on Home and on the Menu.
// Tap the picture to open the details, tap + to add one to the cart.
struct ProductCard: View {
    var product: Product
    @EnvironmentObject var cart: CartViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            NavigationLink {
                ProductDetailView(product: product)
            } label: {
                VStack(alignment: .leading, spacing: 8) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 22).fill(Color(hex: product.tileColorHex))
                        Circle().fill(Color.white.opacity(0.42)).frame(width: 84, height: 84)
                        DrinkSticker(productId: product.id, imageUrl: product.imageUrl)
                            .padding(14)
                    }
                    .frame(height: 124)
                    .overlay(alignment: .topLeading) {
                        Text("★ \(product.rating, specifier: "%.1f")")
                            .font(.dm(12, .bold))
                            .foregroundColor(.ink)
                            .padding(.horizontal, 9)
                            .frame(height: 24)
                            .background(Color.white)
                            .clipShape(Capsule())
                            .padding(8)
                    }

                    VStack(alignment: .leading, spacing: 1) {
                        Text(product.name)
                            .font(.dm(15, .bold))
                            .foregroundColor(.ink)
                            .lineLimit(1)
                        Text(product.tagline)
                            .font(.dm(12))
                            .foregroundColor(.mutedText)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 4)
                }
            }
            .buttonStyle(.plain)

            HStack {
                Text("₹\(product.price)")
                    .font(.dm(15, .bold))
                    .foregroundColor(.ink)
                Spacer()
                Button {
                    cart.add(product: product, size: ProductSize.all[0])
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 15, weight: .heavy))
                        .foregroundColor(.lime)
                        .frame(width: 36, height: 36)
                        .background(Color.ink)
                        .clipShape(Circle())
                }
            }
            .padding(.leading, 4)
        }
        .padding(8)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }
}
