import SwiftUI

struct CartView: View {
    @EnvironmentObject var cart: CartViewModel
    @EnvironmentObject var session: SessionViewModel
    @Binding var selectedTab: AppTab

    @State var showGame = false
    @State var placedOrder: Order?          // set when the order is saved -> shows the success screen

    var body: some View {
        VStack(spacing: 0) {
            header

            if cart.items.isEmpty {
                emptyState
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(cart.items) { item in
                            CartItemRow(item: item)
                        }
                        couponArea
                        billCard
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                }
            }
        }
        .background(Color.appBackground)
        .safeAreaInset(edge: .bottom) {
            if !cart.items.isEmpty {
                slideToPay
            }
        }
        // when the game screen closes, check this order's play again (a game that was quit
        // half way is saved as used up, a finished one shows its coupon)
        .fullScreenCover(isPresented: $showGame, onDismiss: {
            Task {
                await cart.loadOpenGame()
            }
        }) {
            GameFlowView()
        }
        // every time the cart opens, read this order's play from the database
        .task {
            await cart.loadOpenGame()
        }
        .fullScreenCover(item: $placedOrder) { order in
            OrderPlacedView(order: order, selectedTab: $selectedTab)
        }
        .navigationTitle("Cart")
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Pieces of the screen

    var header: some View {
        HStack(spacing: 14) {
            Button {
                selectedTab = .menu
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.ink)
                    .frame(width: 46, height: 46)
                    .background(Color.white)
                    .clipShape(Circle())
            }

            Text("your cart")
                .font(.heading(34)).tracking(-1.02)
                .foregroundColor(.ink)

            Spacer()

            if !cart.items.isEmpty {
                Text(cart.itemCount == 1 ? "1 item" : "\(cart.itemCount) items")
                    .font(.dm(13, .bold))
                    .foregroundColor(.ink)
                    .padding(.horizontal, 13)
                    .frame(height: 30)
                    .background(Color.tileYellow)
                    .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    var emptyState: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "bag")
                .font(.system(size: 56))
                .foregroundColor(.ink)
            Text("nothing here yet")
                .font(.heading(28)).tracking(-0.84)
                .foregroundColor(.ink)
            Text("Your cup is feeling empty. Go find something good.")
                .font(.dm(15))
                .foregroundColor(.mutedText)
                .multilineTextAlignment(.center)
            Button {
                selectedTab = .menu
            } label: {
                Text("browse the menu")
                    .font(.dm(15, .bold))
                    .foregroundColor(.cream)
                    .padding(.horizontal, 28)
                    .frame(height: 52)
                    .background(Color.ink)
                    .clipShape(Capsule())
            }
            .padding(.top, 8)
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity)
    }

    // the coupon banner, or the "coupon applied" row once a code is used
    var couponArea: some View {
        VStack {
            if cart.isFreeCoffeeOrder {
                freeCoffeeNotice
            } else if cart.hasCouponDiscount, let coupon = cart.appliedCoupon {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .heavy))
                        .foregroundColor(.lime)
                        .frame(width: 40, height: 40)
                        .background(Color.ink)
                        .clipShape(Circle())

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Hurrahhh! \(coupon.percentOff)% coupon applied")
                            .font(.dm(15, .heavy))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Text("\(coupon.code) · You save ₹\(cart.couponDiscount) on this order")
                            .font(.dm(12, .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    Spacer(minLength: 4)

                    // remove it for now. You can apply it again until the order is placed.
                    Button {
                        cart.removeCoupon()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Remove coupon")
                }
                .foregroundColor(.ink)
                .padding(.leading, 12)
                .padding(.trailing, 6)
                .frame(height: 64)
                .background(Color.lime)
                .clipShape(Capsule())
            } else if let won = cart.wonCoupon {
                reapplyBanner(won)
            } else {
                playBanner
            }
        }
    }

    // Shown instead of the coupon / game banners while the free coffee reward is unlocked
    var freeCoffeeNotice: some View {
        HStack(spacing: 12) {
            Image(systemName: cart.hasFreeCoffee ? "checkmark" : "cup.and.saucer.fill")
                .font(.system(size: 16, weight: .heavy))
                .foregroundColor(.lime)
                .frame(width: 40, height: 40)
                .background(Color.ink)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(cart.hasFreeCoffee ? "Free coffee applied" : "Add a coffee to use your reward")
                    .font(.dm(15, .heavy))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text("Only 1 discount at a time, coupons are paused")
                    .font(.dm(12, .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 4)
        }
        .foregroundColor(.ink)
        .padding(.horizontal, 12)
        .frame(height: 64)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.tileLilac)
        .clipShape(Capsule())
    }

    // Shown after the won coupon was removed from the cart: tap apply to put it back
    func reapplyBanner(_ coupon: Coupon) -> some View {
        Button {
            cart.reapplyWonCoupon()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "tag")
                    .font(.system(size: 20, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .background(Color.white)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text("\(coupon.percentOff)% coupon is waiting")
                        .font(.dm(16, .heavy))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text("\(coupon.code) · apply before you order")
                        .font(.dm(12, .semibold))
                        .foregroundColor(Color.ink.opacity(0.75))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer(minLength: 4)

                Text("apply")
                    .font(.dm(13, .heavy))
                    .foregroundColor(.cream)
                    .padding(.horizontal, 14)
                    .frame(height: 40)
                    .background(Color.ink)
                    .clipShape(Capsule())
            }
            .foregroundColor(.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(minHeight: 76)
            .background(Color.couponBlue)
            .clipShape(RoundedRectangle(cornerRadius: 28))
            .overlay(
                RoundedRectangle(cornerRadius: 22)
                    .stroke(Color.ink.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                    .padding(5)
            )
        }
        .buttonStyle(.plain)
    }

    // "play & win a discount" banner that opens the Bean Toss game.
    // Greyed out after a play, until the next order is placed.
    var playBanner: some View {
        let locked = cart.hasPlayedGame

        return Button {
            showGame = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "gamecontroller")
                    .font(.system(size: 20, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .background(Color.white)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text(locked ? "game played" : "play & win a discount")
                        .font(.dm(16, .heavy))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(locked ? "Order to play again." : "score big, save up to 30%")
                        .font(.dm(12, .semibold))
                        .foregroundColor(Color.ink.opacity(0.75))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer(minLength: 4)

                HStack(spacing: 4) {
                    Text(locked ? "played" : "play")
                    Image(systemName: locked ? "checkmark" : "chevron.right").font(.system(size: 11, weight: .heavy))
                }
                .font(.dm(13, .heavy))
                .foregroundColor(.cream)
                .padding(.horizontal, 16)
                .frame(height: 40)
                .background(Color.ink)
                .clipShape(Capsule())
            }
            .foregroundColor(.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(minHeight: 76)
            .background(Color.couponBlue)
            .clipShape(RoundedRectangle(cornerRadius: 28))
            // dashed "ticket" edge inside the card
            .overlay(
                RoundedRectangle(cornerRadius: 22)
                    .stroke(Color.ink.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                    .padding(5)
            )
        }
        .buttonStyle(.plain)
        .allowsHitTesting(!locked)      // already played for this order
    }

    var billCard: some View {
        VStack(spacing: 10) {
            billRow(title: "subtotal", value: "₹\(cart.subtotal)")
            if cart.hasFreeCoffee {
                billRow(title: "free coffee reward", value: "−₹\(cart.freeCoffeeDiscount)")
            }
            if cart.hasCouponDiscount {
                billRow(title: "coupon discount", value: "−₹\(cart.couponDiscount)")
            }
            billRow(title: "taxes (5% GST)", value: "₹\(cart.tax)")

            DashedDivider()
                .padding(.vertical, 4)

            HStack(alignment: .firstTextBaseline) {
                Text("total")
                    .font(.dm(15, .bold))
                Spacer()
                Text("₹\(cart.total)")
                    .font(.heading(28)).tracking(-0.84)
            }
            .foregroundColor(.ink)
        }
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    func billRow(title: String, value: String) -> some View {
        HStack {
            Text(title).foregroundColor(.mutedText)
            Spacer()
            Text(value).font(.dm(14, .bold)).foregroundColor(.ink)
        }
        .font(.dm(14))
    }

    var slideToPay: some View {
        VStack(spacing: 8) {
            if cart.errorMessage != "" {
                Text(cart.errorMessage)
                    .font(.dm(13))
                    .foregroundColor(.red)
            }

            SlideToConfirm(title: "slide to pay", highlight: "₹\(cart.total)", arrows: 2, doneTitle: "order placed!") {
                Task {
                    await pay()
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(Color.appBackground)
    }

    // MARK: - Actions

    func pay() async {
        guard session.currentUser != nil else {
            cart.errorMessage = "Please log in again."
            return
        }
        placedOrder = await cart.placeOrder()
    }
}
