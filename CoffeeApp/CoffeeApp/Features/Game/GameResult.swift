import Foundation

// One recorded play of Bean Toss. It comes from the database, which decides the coupon:
// - from the record_game_result function (it also sends percent_off)
// - from the "game_rewards" table, to restore the open play (no percent_off column there)
// The database only accepts a BEAN coupon at checkout if the play was recorded first.
struct GameResult: Decodable {
    let id: UUID
    let score: Int
    let couponCode: String?     // nil when the score was below 20
    let percentOff: Int?

    // Swift uses camelCase, the database columns use snake_case
    enum CodingKeys: String, CodingKey {
        case id, score
        case couponCode = "coupon_code"
        case percentOff = "percent_off"
    }

    // The coupon this play earned (nil when there is none)
    var coupon: Coupon? {
        guard let code = couponCode else { return nil }
        // restored plays have no percent_off, so read it from the code: "BEAN30" -> 30
        let percent = percentOff ?? Int(code.dropFirst(4)) ?? 0
        return Coupon.game(code: code, percentOff: percent)
    }
}
