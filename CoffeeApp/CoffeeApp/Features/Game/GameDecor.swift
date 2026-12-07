import SwiftUI

// Decoration for the game screens: a few sparkles and coffee beans around soft circles.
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

// Soft circles, a few twinkling sparkles and scattered coffee beans. Put it behind the content.
// `lively` adds one more sparkle and bean (used when the player scored well).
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

                sparkle(size: 30, fill: .white).position(x: w * 0.14, y: h * 0.34)
                sparkle(size: 20, fill: .tomato).position(x: w * 0.87, y: h * 0.64)
                sparkle(size: 16, fill: .lime).position(x: w * 0.80, y: h * 0.32)

                bean(angle: -35).position(x: w * 0.13, y: h * 0.64)
                bean(angle: 30).position(x: w * 0.88, y: h * 0.46)
                bean(angle: 70).position(x: w * 0.76, y: h * 0.86)

                if lively {
                    sparkle(size: 14, fill: .white).position(x: w * 0.22, y: h * 0.84)
                    bean(angle: -15).position(x: w * 0.28, y: h * 0.90)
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

    func bean(angle: Double) -> some View {
        CoffeeBeanView()
            .scaleEffect(0.65)
            .rotationEffect(.degrees(angle))
            .opacity(0.9)
    }
}

// A cup in the middle with a few coffee beans dropping towards it. Used on the intro screen.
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

    // The frame is exactly as wide as the cup, so the cup sits in the middle.
    // The handle sticks out to the right without moving the cup.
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
        .frame(width: w, height: rimH / 2 + bodyH, alignment: .topLeading)
    }
}
