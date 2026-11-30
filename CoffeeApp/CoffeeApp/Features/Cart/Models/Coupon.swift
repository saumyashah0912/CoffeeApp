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

    static let all = [
        Coupon(code: "BREW20", description: "20% off on orders above ₹499", percentOff: 20, flatOff: 0, minimumOrder: 499),
        Coupon(code: "FREESIP", description: "₹50 off on orders above ₹299", percentOff: 0, flatOff: 50, minimumOrder: 299)
    ]
}
