import Foundation

// A discount code. Use percentOff OR flatOff (leave the other as 0).
struct Coupon: Identifiable {
    let code: String
    let description: String
    let percentOff: Int
    let flatOff: Int
    let minimumOrder: Int

    var id: String {
        return code
    }

    // MARK: - Bean toss rewards

    // score needed -> discount won. Highest first, so the first match is the best one.
    // Every play wins something: even a score of 0 gets the 5% consolation coupon.
    static let gameTiers: [(minScore: Int, percent: Int)] = [
        (50, 30), (40, 20), (30, 15), (20, 10), (0, 5)
    ]

    // Finds a game coupon from its code, for example "BEAN15" (used to restore a saved win).
    static func gameCoupon(code: String) -> Coupon? {
        return gameTiers.compactMap { gameReward(forScore: $0.minScore) }.first { $0.code == code }
    }

    // The coupon a player wins for their score (5% even for a score of 0).
    static func gameReward(forScore score: Int) -> Coupon? {
        guard let tier = gameTiers.first(where: { score >= $0.minScore }) else { return nil }
        return Coupon(code: "BEAN\(tier.percent)", description: "\(tier.percent)% off won in Bean Toss",
                      percentOff: tier.percent, flatOff: 0, minimumOrder: 0)
    }
}
