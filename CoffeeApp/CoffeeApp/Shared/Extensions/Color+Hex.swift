import SwiftUI

// Lets us write Color(hex: "FFE066") and gives names to the app's colours,
// so we can write .ink or .lime anywhere.
extension Color {
    init(hex: String) {
        var number: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&number)

        let red = Double((number >> 16) & 0xFF) / 255
        let green = Double((number >> 8) & 0xFF) / 255
        let blue = Double(number & 0xFF) / 255

        self.init(red: red, green: green, blue: blue)
    }

    // main colours
    static let appBackground = Color(hex: "FBF6EE")
    static let ink = Color(hex: "16100C")
    static let cream = Color(hex: "FFF6E5")
    static let lime = Color(hex: "CFFF4D")
    static let tomato = Color(hex: "FF5B3A")
    static let mutedText = Color(hex: "6E625A")

    // pastel tiles
    static let tileYellow = Color(hex: "FFE066")
    static let tileMint = Color(hex: "BFF2CF")
    static let tileLilac = Color(hex: "D8C8FF")
    static let tilePeach = Color(hex: "FFC4A8")
    static let tilePink = Color(hex: "FFCFE0")
    static let tileMatcha = Color(hex: "E4FB8E")

    // the "apply coupon" card in the cart (not used by any product)
    static let couponBlue = Color(hex: "BDE0FE")
}
