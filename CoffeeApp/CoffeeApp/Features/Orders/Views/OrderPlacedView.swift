import SwiftUI

// Full-screen "order placed" screen. The picture at the top is the same for every order.
struct OrderPlacedView: View {
    var order: Order
    @Binding var selectedTab: AppTab
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                hero

                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        Text("order")
                            .font(.heading(42)).tracking(-1.26)
                            .foregroundColor(.ink)
                        HighlightText(text: "placed!", size: 42)
                    }

                    Text("We're brewing it now. Grab it at the counter when it's ready.")
                        .font(.dm(15))
                        .foregroundColor(.mutedText)

                    itemsCard
                    summaryCard
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    UnevenRoundedRectangle(topLeadingRadius: 40, topTrailingRadius: 40)
                        .fill(Color.appBackground)
                )
                .padding(.top, -40)
            }
        }
        .background(Color.appBackground.ignoresSafeArea())
        .ignoresSafeArea(edges: .top)
        .safeAreaInset(edge: .bottom) {
            buttons
        }
    }

    // MARK: - Pieces of the screen

    var hero: some View {
        ZStack {
            Color.tileYellow
            Circle().fill(Color.white.opacity(0.35)).frame(width: 330, height: 330)
            Circle().fill(Color.white.opacity(0.45)).frame(width: 220, height: 220)

            illustration
                .offset(y: 20)

            Image(systemName: "sparkle")
                .font(.system(size: 30))
                .foregroundColor(.white)
                .shadow(color: .ink, radius: 0, x: 1, y: 1)
                .offset(x: 120, y: -60)
            Image(systemName: "sparkle")
                .font(.system(size: 18))
                .foregroundColor(.tomato)
                .offset(x: 140, y: 80)

            // confetti
            Capsule().fill(Color.tomato).frame(width: 14, height: 6)
                .overlay(Capsule().stroke(Color.ink, lineWidth: 1.5))
                .rotationEffect(.degrees(-60)).offset(x: -150, y: 50)
            Capsule().fill(Color.lime).frame(width: 14, height: 6)
                .overlay(Capsule().stroke(Color.ink, lineWidth: 1.5))
                .rotationEffect(.degrees(-30)).offset(x: -130, y: 100)
            Capsule().fill(Color.tileLilac).frame(width: 14, height: 6)
                .overlay(Capsule().stroke(Color.ink, lineWidth: 1.5))
                .rotationEffect(.degrees(40)).offset(x: 130, y: -10)
        }
        .frame(height: 340)
        .frame(maxWidth: .infinity)
        .clipped()
    }

    // a paper bag with a green tick next to a takeaway cup
    var illustration: some View {
        ZStack {
            // soft shadow on the floor
            Ellipse().fill(Color.ink.opacity(0.12)).frame(width: 150, height: 12).offset(y: 62)

            // bag
            ZStack {
                // handle
                Circle()
                    .trim(from: 0.5, to: 1)
                    .stroke(Color.ink, lineWidth: 3)
                    .frame(width: 34, height: 34)
                    .offset(y: -58)
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.cream)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.ink, lineWidth: 3))
                    .frame(width: 80, height: 104)
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.lime)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.ink, lineWidth: 3))
                    .frame(width: 44, height: 40)
                    .offset(y: 4)
                Image(systemName: "checkmark")
                    .font(.system(size: 22, weight: .heavy))
                    .foregroundColor(.ink)
                    .offset(y: 4)
            }
            .offset(x: -38)

            // cup
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.ink, lineWidth: 3))
                    .frame(width: 54, height: 76)
                    .offset(y: 14)
                Rectangle().fill(Color.tileLilac).frame(width: 48, height: 30).offset(y: 20)
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.ink)
                    .frame(width: 66, height: 22)
                    .offset(y: -34)
            }
            .offset(x: 46, y: 6)
        }
    }

    var itemsCard: some View {
        VStack(spacing: 12) {
            ForEach(Array(order.items.enumerated()), id: \.offset) { index, item in
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 15)
                            .fill(Color(hex: Product.find(item.productId)?.tileColorHex ?? "FFE066"))
                        DrinkSticker(productId: item.productId)
                            .padding(3)
                    }
                    .frame(width: 46, height: 46)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.name)
                            .font(.dm(15, .bold))
                        if Product.find(item.productId)?.isDrink ?? false {
                            Text(detailLine(for: item))
                                .font(.dm(12))
                                .foregroundColor(.mutedText)
                                .lineLimit(1)
                        }
                    }
                    Spacer()
                    Text("×\(item.quantity)")
                        .font(.dm(12, .heavy))
                        .padding(.horizontal, 10)
                        .frame(height: 26)
                        .background(Color.appBackground)
                        .clipShape(Capsule())
                }
                .foregroundColor(.ink)
            }
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    // for example "Medium · Regular milk · Extra cocoa"
    func detailLine(for item: OrderItem) -> String {
        if let details = item.details, !details.isEmpty {
            return "\(item.size) · \(details)"
        }
        return item.size
    }

    var summaryCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text("order no.").foregroundColor(.mutedText)
                Spacer()
                Text("#\(order.orderNumber ?? 0)").font(.dm(14, .heavy))
            }
            HStack {
                Text("ready in").foregroundColor(.mutedText)
                Spacer()
                Text("about 10 min")
                    .font(.dm(13, .bold))
                    .padding(.horizontal, 12)
                    .frame(height: 26)
                    .background(Color.tileMint)
                    .clipShape(Capsule())
            }
            DashedDivider()
            HStack(alignment: .firstTextBaseline) {
                Text("total paid").font(.dm(14, .bold))
                Spacer()
                Text("₹\(order.total)").font(.heading(26)).tracking(-0.78)
            }
        }
        .font(.dm(14))
        .foregroundColor(.ink)
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    var buttons: some View {
        VStack(spacing: 4) {
            PrimaryButton(title: "back to home") {
                selectedTab = .home
                dismiss()
            }

            Button {
                selectedTab = .menu
                dismiss()
            } label: {
                Text("order something else")
                    .font(.dm(13, .bold))
                    .foregroundColor(.ink)
                    .underline()
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .background(Color.appBackground)
    }
}
