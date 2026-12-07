import SwiftUI

// MARK: - Palette
enum Palette {
    static let cream        = Color(red: 1.00, green: 0.96, blue: 0.89)
    static let creamDark    = Color(red: 0.97, green: 0.91, blue: 0.80)
    static let lavender     = Color(red: 0.80, green: 0.73, blue: 0.98)
    static let lavenderDeep = Color(red: 0.62, green: 0.53, blue: 0.90)
    static let coffee       = Color(red: 0.29, green: 0.17, blue: 0.10)
    static let coffeeLight  = Color(red: 0.47, green: 0.29, blue: 0.18)
    static let lime         = Color(red: 0.71, green: 1.00, blue: 0.23)
    static let cupEdge      = Color(red: 0.93, green: 0.91, blue: 0.96)
}

// MARK: - Background
struct BackgroundView: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Palette.cream, Palette.creamDark],
                           startPoint: .top, endPoint: .bottom)
            GeometryReader { g in
                Circle()
                    .fill(Palette.lavender.opacity(0.28))
                    .frame(width: g.size.width * 0.8, height: g.size.width * 0.8)
                    .position(x: 0, y: g.size.height * 0.12)
                Circle()
                    .fill(Palette.lavender.opacity(0.2))
                    .frame(width: g.size.width * 0.6, height: g.size.width * 0.6)
                    .position(x: g.size.width, y: g.size.height * 0.55)
            }
        }
    }
}

// MARK: - Coffee bean (Shapes + gradient, no images)
struct BeanCrease: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.1))
        p.addCurve(to: CGPoint(x: rect.midX, y: rect.maxY - rect.height * 0.1),
                   control1: CGPoint(x: rect.minX + rect.width * 0.05, y: rect.minY + rect.height * 0.35),
                   control2: CGPoint(x: rect.maxX - rect.width * 0.05, y: rect.minY + rect.height * 0.65))
        return p
    }
}

struct CoffeeBeanView: View {
    var body: some View {
        ZStack {
            Ellipse()
                .fill(LinearGradient(colors: [Palette.coffeeLight, Palette.coffee],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
            Ellipse()
                .fill(Color.white.opacity(0.25))
                .frame(width: 7, height: 11)
                .offset(x: -5, y: -8)
            BeanCrease()
                .stroke(Palette.cream.opacity(0.85),
                        style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
        }
        .frame(width: 24, height: 32)
        .shadow(color: Palette.coffee.opacity(0.25), radius: 3, y: 2)
    }
}

// MARK: - Cup body (trapezoid whose top edge is the FRONT half of the rim ellipse)
struct CupBodyShape: Shape {
    var rimHeight: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let inset = rect.width * 0.14
        let r = rect.width * 0.16
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        // A quad curve peaks at half its control offset, so this dips rimHeight/2.
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY),
                       control: CGPoint(x: rect.midX, y: rect.minY + rimHeight))
        p.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.maxY - r))
        p.addQuadCurve(to: CGPoint(x: rect.maxX - inset - r, y: rect.maxY),
                       control: CGPoint(x: rect.maxX - inset, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX + inset + r, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.minX + inset, y: rect.maxY - r),
                       control: CGPoint(x: rect.minX + inset, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

// MARK: - HUD pill
struct StatPill: View {
    let title: String
    let value: String
    let highlighted: Bool

    var body: some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .kerning(1)
                .opacity(0.7)
            Text(value)
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .monospacedDigit()
        }
        .foregroundStyle(Palette.coffee)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .frame(minWidth: 84)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(highlighted ? Palette.lime : Palette.lavender.opacity(0.55))
        )
    }
}
