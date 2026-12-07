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

    var body: some View {
        switch stage {
        case .intro:
            introScreen
        case .playing:
            ZStack(alignment: .topLeading) {
                BeanTossView { score in
                    stage = .result(score: score)
                }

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
                GameDecor()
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
                    CupWithBeans()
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
                    ForEach(Array(Coupon.gameTiers.filter { $0.minScore > 0 }.reversed().enumerated()), id: \.offset) { index, tier in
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

                Text("Every play wins at least 5% off. One play per order, it unlocks again after you place an order.")
                    .font(.dm(12, .medium))
                    .foregroundColor(.mutedText)

                PrimaryButton(title: "let's play") {
                    cart.hasPlayedGame = true       // the play is used up as soon as it starts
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
                (score >= 20 ? Color.tileYellow : Color.tileLilac)
                GameDecor(lively: score >= 20)
                VStack(spacing: 4) {
                    Spacer()
                    Text(headline(for: score))
                        .font(.heading(30)).tracking(-0.9)
                        .foregroundColor(.ink)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(Color.lime)
                        .clipShape(Capsule())
                        .padding(.bottom, 10)
                    Text("YOU SCORED")
                        .font(.dm(13, .heavy)).tracking(1.5)
                        .foregroundColor(.ink)
                    Text("\(score)")
                        .font(.heading(120)).tracking(-3.6)
                        .foregroundColor(.ink)
                    // one star for every bean that landed in the cup
                    HStack(spacing: 8) {
                        ForEach(0..<GameConfig.maxAttempts, id: \.self) { index in
                            Image(systemName: "star.fill")
                                .font(.system(size: 26))
                                .foregroundColor(index < score / GameConfig.pointsPerHit ? Color.tomato : Color.white.opacity(0.7))
                        }
                    }
                    .padding(.top, 4)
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

                    Text(score >= 20
                         ? "\(reward.code) is applied to your cart. Nice catching."
                         : "\(reward.code) is applied to your cart. Score 20 or more next time for a bigger discount.")
                        .font(.dm(15))
                        .foregroundColor(.mutedText)

                    PrimaryButton(title: "back to my cart") {
                        dismiss()
                    }
                }
            }
            .padding(24)
            .background(Color.appBackground)
        }
        .background(Color.appBackground.ignoresSafeArea())
        // The won coupon goes straight onto the cart, so the cart shows "coupon applied".
        .onAppear {
            if let reward {
                cart.applyGameCoupon(reward)
            }
        }
    }

    // The cheer (or the pat on the back) shown on the result screen
    func headline(for score: Int) -> String {
        switch score {
        case 50...: return "hurrah! perfect score!"
        case 40...: return "hurrah! amazing!"
        case 30...: return "great catching!"
        case 20...: return "nice one!"
        case 10...: return "you were close!"
        default: return "better luck next time!"
        }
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
}
