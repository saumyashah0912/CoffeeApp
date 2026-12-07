import SwiftUI

// Decoration for the game screens: sparkles, squiggles, confetti and a cup with falling beans.
// All drawn with shapes, no images.

// A four-point sparkle star
struct SparkleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let c = CGPoint(x: rect.midX, y: rect.midY)
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.midY), control: c)
        p.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control: c)
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.midY), control: c)
        p.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY), control: c)
        p.closeSubpath()
        return p
    }
}

// A wavy line
struct SquiggleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let waves = 3
        let step = rect.width / CGFloat(waves * 2)
        p.move(to: CGPoint(x: rect.minX, y: rect.midY))
        for i in 0..<(waves * 2) {
            let endX = rect.minX + step * CGFloat(i + 1)
            let controlY = i % 2 == 0 ? rect.minY : rect.maxY
            p.addQuadCurve(to: CGPoint(x: endX, y: rect.midY),
                           control: CGPoint(x: endX - step / 2, y: controlY))
        }
        return p
    }
}

// Soft circles, twinkling sparkles, squiggles and confetti. Put it behind the content of a screen.
// `lively` adds extra confetti and sparkles (used when the player won something).
struct GameDecor: View {
    var lively = false
    @State private var twinkle = false

    var body: some View {
        GeometryReader { g in
            let w = g.size.width
            let h = g.size.height

            ZStack {
                Circle().fill(Color.white.opacity(0.35))
                    .frame(width: w * 1.0, height: w * 1.0)
                    .position(x: w / 2, y: h * 0.52)
                Circle().fill(Color.white.opacity(0.45))
                    .frame(width: w * 0.64, height: w * 0.64)
                    .position(x: w / 2, y: h * 0.52)

                sparkle(size: 36, fill: .white).position(x: w * 0.14, y: h * 0.30)
                sparkle(size: 22, fill: .tomato).position(x: w * 0.86, y: h * 0.72)
                sparkle(size: 18, fill: .lime).position(x: w * 0.82, y: h * 0.30)
                sparkle(size: 14, fill: .white).position(x: w * 0.22, y: h * 0.80)

                squiggle(.tomato).position(x: w * 0.24, y: h * 0.14).rotationEffect(.degrees(-12))
                squiggle(.ink.opacity(0.7)).position(x: w * 0.80, y: h * 0.86).rotationEffect(.degrees(8))

                confetti(.tomato, angle: -60).position(x: w * 0.10, y: h * 0.58)
                confetti(.lime, angle: -30).position(x: w * 0.90, y: h * 0.50)
                confetti(.tileLilac, angle: 40).position(x: w * 0.74, y: h * 0.16)

                if lively {
                    sparkle(size: 26, fill: .white).position(x: w * 0.88, y: h * 0.14)
                    sparkle(size: 16, fill: .tomato).position(x: w * 0.12, y: h * 0.44)
                    sparkle(size: 20, fill: .lime).position(x: w * 0.30, y: h * 0.88)
                    confetti(.tomato, angle: 25).position(x: w * 0.66, y: h * 0.90)
                    confetti(.lime, angle: -50).position(x: w * 0.34, y: h * 0.10)
                    confetti(.white, angle: 70).position(x: w * 0.92, y: h * 0.88)
                    confetti(.tileLilac, angle: -20).position(x: w * 0.06, y: h * 0.80)
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                twinkle = true
            }
        }
    }

    func sparkle(size: CGFloat, fill: Color) -> some View {
        SparkleShape()
            .fill(fill)
            .overlay(SparkleShape().stroke(Color.ink, lineWidth: 1.5))
            .frame(width: size, height: size)
            .scaleEffect(twinkle ? 1.15 : 0.85)
            .rotationEffect(.degrees(twinkle ? 8 : -8))
    }

    func squiggle(_ color: Color) -> some View {
        SquiggleShape()
            .stroke(color, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
            .frame(width: 54, height: 14)
    }

    func confetti(_ color: Color, angle: Double) -> some View {
        Capsule().fill(color)
            .overlay(Capsule().stroke(Color.ink, lineWidth: 1.5))
            .frame(width: 16, height: 7)
            .rotationEffect(.degrees(angle))
    }
}

// A cup with a few coffee beans dropping towards it. Used on the intro screen.
struct CupWithBeans: View {
    @State private var drop = false

    var body: some View {
        ZStack {
            // beans falling (they bob up and down a little)
            CoffeeBeanView().rotationEffect(.degrees(-30)).offset(x: -34, y: drop ? -92 : -108)
            CoffeeBeanView().rotationEffect(.degrees(25)).offset(x: 30, y: drop ? -128 : -112)
            CoffeeBeanView().rotationEffect(.degrees(-10)).scaleEffect(0.8).offset(x: 2, y: drop ? -52 : -64)

            cup
                .offset(y: 54)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                drop = true
            }
        }
    }

    var cup: some View {
        let w: CGFloat = 130
        let rimH = w * 0.3
        let bodyH = w * 0.85

        return ZStack(alignment: .topLeading) {
            // handle
            Circle()
                .stroke(Palette.cupEdge, lineWidth: w * 0.09)
                .frame(width: bodyH * 0.5, height: bodyH * 0.5)
                .offset(x: w * 0.78, y: rimH / 2 + bodyH * 0.15)
            // coffee in the opening
            Ellipse()
                .fill(RadialGradient(colors: [Palette.coffeeLight, Palette.coffee],
                                     center: .center, startRadius: 2, endRadius: w * 0.5))
                .frame(width: w, height: rimH)
            Ellipse()
                .stroke(Color.white, lineWidth: 4)
                .frame(width: w, height: rimH)
            // the white body
            CupBodyShape(rimHeight: rimH)
                .fill(LinearGradient(colors: [.white, Palette.cupEdge],
                                     startPoint: .leading, endPoint: .trailing))
                .overlay(
                    Rectangle()
                        .fill(Palette.lavender)
                        .frame(height: bodyH * 0.3)
                        .offset(y: bodyH * 0.12)
                )
                .clipShape(CupBodyShape(rimHeight: rimH))
                .overlay(CupBodyShape(rimHeight: rimH).stroke(Palette.coffee.opacity(0.25), lineWidth: 2))
                .frame(width: w, height: bodyH)
                .shadow(color: Palette.coffee.opacity(0.18), radius: 8, y: 6)
                .offset(y: rimH / 2)
        }
        .frame(width: w * 1.3, height: rimH / 2 + bodyH, alignment: .topLeading)
    }
}
