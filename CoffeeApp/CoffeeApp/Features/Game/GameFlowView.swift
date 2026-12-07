import SwiftUI

// The whole game journey: intro screen -> 5 throws -> result screen.
// Shown full screen from the cart. A won coupon is applied to the cart from the result screen.
struct GameFlowView: View {
    @EnvironmentObject var cart: CartViewModel
    @Environment(\.dismiss) var dismiss

    enum Stage: Equatable {
        case intro
        case playing
        case result(score: Int)
    }

    @State private var stage: Stage = .intro
    @State private var round = 0            // changes on "play again" so the game starts fresh

    var body: some View {
        switch stage {
        case .intro:
            introScreen
        case .playing:
            ZStack(alignment: .topLeading) {
                BeanTossView { score in
                    stage = .result(score: score)
                }
                .id(round)

                closeButton
                    .padding(.leading, 16)
                    .padding(.top, 8)
            }
        case .result(let score):
            resultScreen(score: score)
        }
    }

    // MARK: - Intro

    var introScreen: some View {
        VStack(spacing: 0) {
            ZStack {
                Color.tileLilac
                VStack {
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.ink)
                                .frame(width: 46, height: 46)
                                .background(Color.white)
                                .clipShape(Circle())
                        }
                        Spacer()
                        Text("up to 30% off")
                            .font(.dm(13, .heavy))
                            .foregroundColor(.ink)
                            .padding(.horizontal, 14)
                            .frame(height: 34)
                            .background(Color.lime)
                            .clipShape(Capsule())
                    }
                    Spacer()
                    CoffeeBeanView()
                        .scaleEffect(2.4)
                        .rotationEffect(.degrees(-25))
                    Spacer()
                }
                .padding(24)
            }
            .frame(maxHeight: .infinity)

            VStack(alignment: .leading, spacing: 14) {
                (Text("play, score, ") + Text(" save. ").foregroundColor(.ink))
                    .font(.heading(34)).tracking(-1.02)
                    .foregroundColor(.ink)

                Text("You get \(GameConfig.maxAttempts) throws. Drop a bean in the cup to score \(GameConfig.pointsPerHit). The higher your score, the bigger your discount.")
                    .font(.dm(15))
                    .foregroundColor(.mutedText)

                // 20, 30, 40, 50 -> 10%, 15%, 20%, 30%
                HStack(spacing: 8) {
                    ForEach(Array(Coupon.gameTiers.reversed().enumerated()), id: \.offset) { index, tier in
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(tier.percent)%")
                                .font(.heading(22)).tracking(-0.66)
                            Text("score \(tier.minScore)\(tier.minScore == 50 ? "" : "+")")
                                .font(.dm(11, .medium))
                        }
                        .foregroundColor(.ink)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background([Color.tileMint, Color.tileMatcha, Color.tileYellow, Color.tilePeach][index])
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }

                PrimaryButton(title: "let's play") {
                    stage = .playing
                }
                .padding(.top, 8)

                Button("maybe later") { dismiss() }
                    .font(.dm(14, .bold))
                    .foregroundColor(.ink)
                    .underline()
                    .frame(maxWidth: .infinity)
            }
            .padding(24)
            .background(Color.appBackground)
        }
        .background(Color.appBackground.ignoresSafeArea())
    }

    // MARK: - Result

    func resultScreen(score: Int) -> some View {
        let reward = Coupon.gameReward(forScore: score)

        return VStack(spacing: 0) {
            ZStack {
                (reward == nil ? Color.tileLilac : Color.tileYellow)
                VStack(spacing: 4) {
                    Spacer()
                    Text("YOU SCORED")
                        .font(.dm(13, .heavy)).tracking(1.5)
                        .foregroundColor(.ink)
                    Text("\(score)")
                        .font(.heading(120)).tracking(-3.6)
                        .foregroundColor(.ink)
                    Spacer()
                }
                VStack {
                    HStack {
                        closeButton
                        Spacer()
                    }
                    Spacer()
                }
                .padding(24)
            }
            .frame(maxHeight: .infinity)

            VStack(alignment: .leading, spacing: 14) {
                if let reward {
                    Text("YOU UNLOCKED")
                        .font(.dm(12, .heavy)).tracking(1)
                        .foregroundColor(.ink)

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(reward.percentOff)% off")
                                .font(.heading(38)).tracking(-1.14)
                            Text("on your current order")
                                .font(.dm(13, .medium))
                        }
                        Spacer()
                        Image(systemName: "checkmark")
                            .font(.system(size: 18, weight: .heavy))
                            .foregroundColor(.lime)
                            .frame(width: 48, height: 48)
                            .background(Color.ink)
                            .clipShape(Circle())
                    }
                    .foregroundColor(.ink)
                    .padding(20)
                    .background(Color.lime)
                    .clipShape(RoundedRectangle(cornerRadius: 28))

                    let saving = Int((Double(cart.subtotal) * Double(reward.percentOff) / 100).rounded())
                    Text("That takes ₹\(saving) off your cart. Nice catching.")
                        .font(.dm(15))
                        .foregroundColor(.mutedText)

                    PrimaryButton(title: "apply to my cart") {
                        cart.applyGameCoupon(reward)
                        dismiss()
                    }
                } else {
                    Text("so close!")
                        .font(.heading(34)).tracking(-1.02)
                        .foregroundColor(.ink)
                    Text("Score \(Coupon.gameTiers.last?.minScore ?? 20) or more to unlock a discount. Give it another go.")
                        .font(.dm(15))
                        .foregroundColor(.mutedText)

                    PrimaryButton(title: "play again") {
                        playAgain()
                    }
                }

                if reward != nil {
                    Button("play again") { playAgain() }
                        .font(.dm(14, .bold))
                        .foregroundColor(.ink)
                        .underline()
                        .frame(maxWidth: .infinity)
                } else {
                    Button("back to cart") { dismiss() }
                        .font(.dm(14, .bold))
                        .foregroundColor(.ink)
                        .underline()
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(24)
            .background(Color.appBackground)
        }
        .background(Color.appBackground.ignoresSafeArea())
    }

    // MARK: - Pieces

    var closeButton: some View {
        Button { dismiss() } label: {
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.ink)
                .frame(width: 46, height: 46)
                .background(Color.white)
                .clipShape(Circle())
        }
    }

    func playAgain() {
        round += 1
        stage = .playing
    }
}
