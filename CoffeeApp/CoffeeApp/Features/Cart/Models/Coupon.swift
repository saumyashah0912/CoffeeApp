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

    // Only for SHOWING the prizes on the game's intro screen (score needed -> discount).
    // The database decides the real coupon when the game result is recorded.
    static let gameTiers: [(minScore: Int, percent: Int)] = [
        (50, 30), (40, 20), (30, 15), (20, 10)
    ]

    // A coupon the database gave us after a game, for example code "BEAN30" with 30 percent
    static func game(code: String, percentOff: Int) -> Coupon {
        return Coupon(code: code, description: "\(percentOff)% off won in Bean Toss",
                      percentOff: percentOff, flatOff: 0, minimumOrder: 0)
    }
}
