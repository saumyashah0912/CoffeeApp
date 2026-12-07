import SwiftUI

// Opens when you tap a product. Choose a size, milk and add-ons (drinks only),
// pick how many, and add it to the cart.
struct ProductDetailView: View {
    var product: Product

    @EnvironmentObject var cart: CartViewModel
    @Environment(\.dismiss) var dismiss
    @State var selectedSize = ProductSize.all[1]        // Medium is the default
    @State var selectedMilk = MilkOption.all[0]
    @State var selectedAddOns: Set<AddOn> = []
    @State var quantity = 1
    @State var isFavourite = false

    // price of one: size + add-ons
    var unitPrice: Int {
        let extras = selectedAddOns.reduce(0) { $0 + $1.price }
        return product.finalPrice(for: selectedSize) + (product.isDrink ? extras : 0)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                hero

                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .center) {
                        Text(product.name.lowercased())
                            .font(.heading(34)).tracking(-1.02)
                            .foregroundColor(.ink)
                        Spacer()
                        Text("★ \(product.rating, specifier: "%.1f")")
                            .font(.dm(13, .bold))
                            .foregroundColor(.ink)
                            .padding(.horizontal, 12)
                            .frame(height: 28)
                            .background(Color.tileYellow)
                            .clipShape(Capsule())
                    }

                    Text(product.description)
                        .font(.dm(15))
                        .foregroundColor(.mutedText)

                    if product.isDrink {
                        sizePicker
                        if product.supportsMilk {
                            milkPicker
                        }
                        addOnPicker
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    UnevenRoundedRectangle(topLeadingRadius: 40, topTrailingRadius: 40)
                        .fill(Color.appBackground)
                )
                .padding(.top, -36)
            }
        }
        .background(Color.appBackground)
        .ignoresSafeArea(edges: .top)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .safeAreaInset(edge: .bottom) {
            addToCartBar
        }
    }

    // MARK: - Pieces of the screen

    // big coloured picture with the round back and heart buttons
    var hero: some View {
        ZStack {
            Color(hex: product.tileColorHex)
            Circle().fill(Color.white.opacity(0.42)).frame(width: 260, height: 260)
            DrinkSticker(productId: product.id, imageUrl: product.imageUrl)
                .frame(width: 230, height: 230)
                .padding(.top, 30)
        }
        .frame(height: 340)
        .overlay(alignment: .topLeading) {
            circleButton(icon: "chevron.left") {
                dismiss()
            }
            .padding(.leading, 20)
            .padding(.top, 60)
        }
        .overlay(alignment: .topTrailing) {
            circleButton(icon: isFavourite ? "heart.fill" : "heart") {
                isFavourite.toggle()
            }
            .padding(.trailing, 20)
            .padding(.top, 60)
        }
    }

    func circleButton(icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.ink)
                .frame(width: 44, height: 44)
                .background(Color.white)
                .clipShape(Circle())
        }
    }

    func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.heading(20)).tracking(-0.6)
            .foregroundColor(.ink)
    }

    var sizePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("size")

            HStack(spacing: 10) {
                ForEach(ProductSize.all, id: \.name) { size in
                    let isSelected = selectedSize.name == size.name
                    let cupSize: CGFloat = size.name == "Small" ? 16 : (size.name == "Medium" ? 20 : 24)

                    Button {
                        selectedSize = size
                    } label: {
                        VStack(spacing: 2) {
                            Image(systemName: "cup.and.saucer")
                                .font(.system(size: cupSize))
                                .foregroundColor(isSelected ? Color.lime : Color.ink)
                                .frame(height: 26)
                            Text(size.name)
                                .font(.dm(14, .bold))
                            Text(size.volume)
                                .font(.dm(11))
                                .opacity(0.8)
                        }
                        .foregroundColor(isSelected ? Color.cream : Color.ink)
                        .frame(maxWidth: .infinity, minHeight: 82)
                        .background(isSelected ? Color.ink : Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                    }
                }
            }
        }
    }

    var milkPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("milk")

            HStack(spacing: 0) {
                ForEach(MilkOption.all, id: \.self) { milk in
                    let isSelected = selectedMilk == milk

                    Button {
                        selectedMilk = milk
                    } label: {
                        Text(milk)
                            .font(.dm(13, .bold))
                            .foregroundColor(isSelected ? Color.cream : Color.ink)
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(isSelected ? Color.ink : Color.clear)
                            .clipShape(Capsule())
                    }
                }
            }
            .padding(4)
            .background(Color.white)
            .clipShape(Capsule())
        }
    }

    var addOnPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                sectionTitle("add-ons")
                Spacer()
                Text("pick any")
                    .font(.dm(12))
                    .foregroundColor(.mutedText)
            }

            FlowLayout(spacing: 8) {
                ForEach(AddOn.all) { addOn in
                    let isSelected = selectedAddOns.contains(addOn)

                    Button {
                        if isSelected {
                            selectedAddOns.remove(addOn)
                        } else {
                            selectedAddOns.insert(addOn)
                        }
                    } label: {
                        HStack(spacing: 5) {
                            if isSelected {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 10, weight: .heavy))
                            }
                            Text(addOn.name).font(.dm(13, .bold))
                            Text("+₹\(addOn.price)").font(.dm(13)).foregroundColor(Color.ink.opacity(0.7))
                        }
                        .foregroundColor(.ink)
                        .padding(.horizontal, 14)
                        .frame(height: 38)
                        .background(isSelected ? Color.lime : Color.white)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(isSelected ? Color.ink : Color.ink.opacity(0.08), lineWidth: 1))
                    }
                }
            }
        }
    }

    // quantity stepper + black "add to cart" pill with the price
    var addToCartBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 0) {
                Button {
                    quantity = max(1, quantity - 1)
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.ink)
                        .frame(width: 44, height: 56)
                }
                Text("\(quantity)")
                    .font(.dm(15, .bold))
                    .foregroundColor(.ink)
                    .frame(minWidth: 20)
                Button {
                    quantity = min(9, quantity + 1)
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.ink)
                        .frame(width: 44, height: 56)
                }
            }
            .background(Color.white)
            .clipShape(Capsule())

            Button {
                cart.add(product: product, size: selectedSize, milk: selectedMilk,
                         addOns: Array(selectedAddOns), quantity: quantity)
                dismiss()
            } label: {
                HStack {
                    Text("add to cart")
                        .font(.dm(15, .bold))
                        .foregroundColor(.cream)
                    Spacer()
                    Text("₹\(unitPrice * quantity)")
                        .font(.dm(16, .heavy))
                        .foregroundColor(.lime)
                }
                .padding(.horizontal, 24)
                .frame(height: 56)
                .background(Color.ink)
                .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(Color.appBackground)
    }
}

// Puts chips side by side and wraps to the next line when the row is full.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var widest: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > maxWidth {
                y += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: widest, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX && x + size.width > bounds.maxX {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
