import SwiftUI
import CoreText

// The app's two fonts (see the design tokens page):
// - headings: Bricolage Grotesque 800, lowercase, tight tracking (-0.03em)
// - body: DM Sans 400 / 500 / 700
// If a font can't be loaded, SwiftUI quietly falls back to the system font.
extension Font {
    static func heading(_ size: CGFloat) -> Font {
        return .custom("BricolageGrotesque-96ptExtraBold_ExtraBold", size: size)
    }

    static func dm(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        let name: String
        switch weight {
        case .medium: name = "DMSans-9ptRegular_Medium"
        case .semibold: name = "DMSans-9ptRegular_SemiBold"
        case .bold: name = "DMSans-9ptRegular_Bold"
        case .heavy, .black: name = "DMSans-9ptRegular_ExtraBold"
        default: name = "DMSans-9ptRegular_Regular"
        }
        return .custom(name, size: size)
    }
}

extension View {
    // Heading look: Bricolage 800 with -0.03em tracking.
    func headingStyle(_ size: CGFloat) -> some View {
        self.font(.heading(size)).tracking(-0.03 * size)
    }
}

// Loads the font files that live in the app bundle.
// Called once when the app starts.
enum AppFonts {
    static func register() {
        for file in ["DMSans", "BricolageGrotesque"] {
            if let url = Bundle.main.url(forResource: file, withExtension: "ttf") {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }
    }
}
