import SwiftUI

struct HomeView: View {
    @StateObject var viewModel = HomeViewModel()
    @EnvironmentObject var cart: CartViewModel
    @EnvironmentObject var store: ProductStore
    @Binding var selectedTab: AppTab

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                searchBar
                promoCard
                bentoRow
                sectionHeader
                suggestionsRow
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 16)
        }
        .background(Color.appBackground)
        .navigationTitle("Home")                    // this name is shown on the Back button of Profile
        .toolbar(.hidden, for: .navigationBar)
    }

    var header: some View {
        HStack(alignment: .top) {
            Text("what are we\nsipping today?")
                .font(.heading(34)).tracking(-1.02)
                .foregroundColor(.ink)
            Spacer()
            AvatarLink()
        }
    }

    // looks like a search box; tapping it opens the menu where the real search lives
    var searchBar: some View {
        Button {
            selectedTab = .menu
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.ink)
                Text("Search coffee, drinks...")
                    .font(.dm(15))
                    .foregroundColor(.mutedText)
                Spacer()
                Image(systemName: "mic.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.lime)
                    .frame(width: 38, height: 38)
                    .background(Color.ink)
                    .clipShape(Circle())
            }
            .padding(.leading, 18)
            .padding(.trailing, 7)
            .frame(height: 52)
            .background(Color.white)
            .clipShape(Capsule())
        }
    }

    var promoCard: some View {
        ZStack(alignment: .leading) {
            Color.ink

            // soft dark-green circle behind the cup
            Circle()
                .fill(Color.lime.opacity(0.10))
                .frame(width: 210, height: 210)
                .offset(x: 170, y: 10)

            VStack(alignment: .leading, spacing: 6) {
                Text("SPECIAL OFFER")
                    .font(.dm(11, .bold))
                    .foregroundColor(.ink)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.lime)
                    .clipShape(Capsule())

                HStack(spacing: 10) {
                    Text("20%").foregroundColor(.cream)
                    Text("off").foregroundColor(.lime)
                }
                .font(.heading(50)).tracking(-1.5)

                Text("on orders above ₹499")
                    .font(.dm(13))
                    .foregroundColor(Color.cream.opacity(0.78))

                Button {
                    selectedTab = .menu
                } label: {
                    HStack(spacing: 8) {
                        Text("order now").font(.dm(13, .bold))
                        Image(systemName: "arrow.right").font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(.ink)
                    .padding(.horizontal, 16)
                    .frame(height: 34)
                    .background(Color.lime)
                    .clipShape(Capsule())
                }
            }
            .padding(20)

            DrinkSticker(productId: "cappuccino")
                .frame(width: 170, height: 170)
                .offset(x: 185, y: 22)
        }
        .frame(height: 172)
        .clipShape(RoundedRectangle(cornerRadius: 32))
    }

    var bentoRow: some View {
        HStack(spacing: 12) {
            streakButton
            if let usual = viewModel.usualProduct(in: store.products) {
                usualCard(usual)
            }
        }
    }

    // When the free coffee is unlocked, tapping the card opens the menu to pick it.
    // (Not .disabled, because that would fade the card; the tap just does nothing before that.)
    var streakButton: some View {
        Button {
            if cart.isFreeCoffeeOrder {
                selectedTab = .menu
            }
        } label: {
            streakCard
        }
        .buttonStyle(.plain)
    }

    // The streak card. Once 6 cups are collected it shows "free coffee" in the same layout
    // as the "your usual" card, so it is clear a reward is waiting.
    var streakCard: some View {
        let unlocked = cart.isFreeCoffeeOrder

        return VStack(alignment: .leading, spacing: 0) {
            Text("CUP STREAK")
                .font(.dm(11, .bold))
            Spacer(minLength: 0)

            if unlocked {
                // same layout as the "your usual" card: title, small line, button
                Text("free coffee")
                    .font(.dm(18, .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text("6/6")
                    .font(.dm(12, .medium))
                    .foregroundColor(Color.ink.opacity(0.7))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.top, 2)
                Text("pick yours")
                    .font(.dm(12, .bold))
                    .foregroundColor(.cream)
                    .padding(.horizontal, 14)
                    .frame(height: 30)
                    .background(Color.ink)
                    .clipShape(Capsule())
                    .padding(.top, 6)
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(cart.cupsCollected)")
                        .font(.heading(32)).tracking(-0.96)
                    Text("/ \(CartViewModel.cupsForFreeCoffee)")
                        .font(.dm(15, .bold))
                        .foregroundColor(Color.ink.opacity(0.65))
                }

                HStack(spacing: 4) {
                    ForEach(0..<CartViewModel.cupsForFreeCoffee, id: \.self) { index in
                        Circle()
                            .fill(index < cart.cupsCollected ? Color.ink : Color.clear)
                            .overlay(Circle().strokeBorder(Color.ink, lineWidth: 2))
                            .frame(width: 9, height: 9)
                    }
                }
                .padding(.top, 6)

                Text("\(CartViewModel.cupsForFreeCoffee - cart.cupsCollected) more for a free one")
                    .font(.dm(12, .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .padding(.top, 6)
            }
        }
        .foregroundColor(.ink)
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 128, maxHeight: 128, alignment: .leading)
        .background(Color.tileLilac)
        .overlay(alignment: .topTrailing) {
            if unlocked {
                freeCoffeeSticker
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    // A small animated gift icon in the top corner of the unlocked streak card.
    // It is kept small and in the corner so it never touches the title text.
    var freeCoffeeSticker: some View {
        Image(systemName: "gift.fill")
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(.tomato)
            .symbolEffect(.bounce, options: .repeating.speed(0.6))
            .frame(width: 36, height: 36)
            .background(Color.white)
            .clipShape(Circle())
            .padding(.top, 12)
            .padding(.trailing, 12)
            .accessibilityHidden(true)
    }

    func usualCard(_ usual: Product) -> some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 2) {
                Text("YOUR USUAL")
                    .font(.dm(11, .bold))
                Spacer()
                Text(usual.name.lowercased())
                    .font(.dm(18, .bold))
                Text("₹\(usual.price)")
                    .font(.dm(12, .medium))
                    .foregroundColor(Color.ink.opacity(0.7))
                Button {
                    cart.add(product: usual, size: ProductSize.all[0])
                } label: {
                    Text("reorder")
                        .font(.dm(12, .bold))
                        .foregroundColor(.cream)
                        .padding(.horizontal, 14)
                        .frame(height: 30)
                        .background(Color.ink)
                        .clipShape(Capsule())
                }
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            DrinkSticker(productId: usual.id, imageUrl: usual.imageUrl)
                .frame(width: 80, height: 80)
                .rotationEffect(.degrees(8))
                .offset(x: 8, y: -6)
        }
        .foregroundColor(.ink)
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 128, maxHeight: 128, alignment: .leading)
        .background(Color.tileMint)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    var sectionHeader: some View {
        HStack {
            Text("you may also like")
                .font(.heading(22)).tracking(-0.66)
                .foregroundColor(.ink)
            Spacer()
            Button {
                selectedTab = .menu
            } label: {
                Text("see all")
                    .font(.dm(14, .bold))
                    .foregroundColor(.ink)
                    .underline()
            }
        }
        .padding(.top, 4)
    }

    var suggestionsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(viewModel.suggestions(in: store.products)) { product in
                    ProductCard(product: product)
                        .frame(width: 160)
                }
            }
            .padding(.horizontal, 24)
        }
        .padding(.horizontal, -24)      // lets the cards scroll edge to edge
    }
}
