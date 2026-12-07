import SwiftUI

// One past order in the Profile card: stickers, product names, date and total.
struct OrderRow: View {
    var order: Order

    var body: some View {
        HStack(spacing: 12) {
            // up to two overlapping stickers
            HStack(spacing: -14) {
                ForEach(Array(order.items.prefix(2).enumerated()), id: \.offset) { index, item in
                    DrinkSticker(productId: item.productId, imageUrl: item.product.imageUrl)
                        .padding(4)
                        .frame(width: 44, height: 44)
                        .background(Color.appBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white, lineWidth: 2))
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(order.items.map { $0.product.name }.joined(separator: ", "))
                    .font(.dm(15, .medium))
                    .foregroundColor(.ink)
                    .lineLimit(1)
                Text("\(dateText) · #\(order.orderNumber) · \(order.statusText)")
                    .font(.dm(12))
                    .foregroundColor(.mutedText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Spacer(minLength: 8)

            Text("₹\(order.total)")
                .font(.dm(15, .medium))
                .foregroundColor(.mutedText)

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.mutedText.opacity(0.7))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    // for example "26 Nov"
    var dateText: String {
        return order.placedAt.formatted(.dateTime.day().month())
    }
}
