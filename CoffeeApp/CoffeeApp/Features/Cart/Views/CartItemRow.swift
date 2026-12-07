import SwiftUI

// One product row inside the cart: picture, name, price, + / - buttons.
struct CartItemRow: View {
    var item: CartItem
    @EnvironmentObject var cart: CartViewModel

    var body: some View {
        HStack(spacing: 12) {
            // sticker on its colour tile
            ZStack {
                RoundedRectangle(cornerRadius: 22).fill(Color(hex: item.product.tileColorHex))
                DrinkSticker(productId: item.product.id, imageUrl: item.product.imageUrl)
                    .padding(6)
            }
            .frame(width: 84, height: 84)

            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.product.name)
                            .font(.dm(16, .bold))
                            .foregroundColor(.ink)
                        if item.product.isDrink {
                            Text(item.detailText)
                                .font(.dm(12))
                                .foregroundColor(.mutedText)
                                .lineLimit(2)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Spacer()
                    Button {
                        cart.remove(item)
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.mutedText)
                            .frame(width: 32, height: 32)
                    }
                }

                HStack {
                    Text("₹\(item.total)")
                        .font(.dm(17, .heavy))
                        .foregroundColor(.ink)
                    Spacer()
                    quantityStepper
                }
            }
        }
        .padding(10)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    var quantityStepper: some View {
        HStack(spacing: 0) {
            Button {
                cart.decrease(item)
            } label: {
                Image(systemName: "minus")
                    .font(.system(size: 14, weight: .heavy))
                    .foregroundColor(.ink)
                    .opacity(item.quantity <= 1 ? 0.3 : 1)
                    .frame(width: 38, height: 38)
            }

            Text("\(item.quantity)")
                .font(.dm(15, .bold))
                .foregroundColor(.ink)
                .frame(minWidth: 18)

            Button {
                cart.increase(item)
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .heavy))
                    .foregroundColor(.lime)
                    .frame(width: 38, height: 38)
                    .background(Color.ink)
                    .clipShape(Circle())
            }
        }
        .padding(3)
        .background(Color.appBackground)
        .clipShape(Capsule())
    }
}
