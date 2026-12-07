import SwiftUI

// MARK: - Main game view
// Plays one round (5 throws). When the last throw has landed it calls onFinish with the score.
struct BeanTossView: View {
    let onFinish: (Int) -> Void

    @State private var engine = GameEngine()

    var body: some View {
        ZStack {
            BackgroundView().ignoresSafeArea()

            GeometryReader { geo in
                // TimelineView(.animation) calls this closure every display frame.
                TimelineView(.animation) { timeline in
                    // 1) advance the simulation by the real elapsed time
                    let _ = engine.update(date: timeline.date, size: geo.size)
                    // 2) draw the result
                    GameScene(engine: engine, tick: engine.time)
                        .frame(width: geo.size.width, height: geo.size.height)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        engine.dragChanged(startLocation: value.startLocation,
                                           location: value.location, time: value.time)
                    }
                    .onEnded { value in
                        engine.dragEnded(endTime: value.time)
                    }
            )
        }
        .preferredColorScheme(.light)
        // Wait for the last throw to finish, let the player see the final message, then report the score.
        .task {
            while !engine.isOver {
                try? await Task.sleep(for: .milliseconds(100))
                if Task.isCancelled { return }
            }
            try? await Task.sleep(for: .milliseconds(900))
            if Task.isCancelled { return }
            onFinish(engine.score)
        }
    }
}

// MARK: - Scene (draws whatever the engine currently says)
// `tick` changes every frame; it makes SwiftUI re-run `body` even though the
// `engine` reference itself never changes.
struct GameScene: View {
    let engine: GameEngine
    let tick: Double

    var body: some View {
        ZStack {
            counter
            startLine
            cupLayer(front: false)
            ring
            if engine.beanState == .scoring { bean }     // bean sinks BEHIND the cup's front lip
            cupLayer(front: true)
            if engine.beanState != .scoring { bean }     // flying bean passes IN FRONT of the cup
            particleLayer
            messageLayer
            hud
            hint
        }
        .allowsHitTesting(false)
    }

    // MARK: Pieces

    private var counter: some View {
        let top = engine.startLineY
        let h = engine.size.height - top
        return Rectangle()
            .fill(Palette.lavender.opacity(0.22))
            .frame(height: h)
            .position(x: engine.size.width / 2, y: top + h / 2)
    }

    private var startLine: some View {
        let y = engine.startLineY
        let w = engine.size.width
        return Path { p in
            p.move(to: CGPoint(x: 16, y: y))
            p.addLine(to: CGPoint(x: w - 16, y: y))
        }
        .stroke(Palette.lavenderDeep.opacity(0.75),
                style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [2, 9]))
    }

    private var bean: some View {
        CoffeeBeanView()
            .rotationEffect(.degrees(engine.beanAngle))
            .scaleEffect(engine.beanScale)
            .position(engine.beanPos)
    }

    @ViewBuilder
    private var ring: some View {
        if let born = engine.ringBorn {
            let age = engine.time - born
            if age < 0.6 {
                let p = CGFloat(age / 0.6)
                Ellipse()
                    .stroke(Palette.lime, lineWidth: 6 * (1 - p))
                    .frame(width: engine.cupWidth * (0.8 + p * 1.0),
                           height: engine.cupWidth * 0.3 * (0.8 + p * 1.0))
                    .opacity(Double(1 - p))
                    .position(x: engine.cupX, y: engine.rimY)
            }
        }
    }

    private var particleLayer: some View {
        ForEach(engine.particles) { p in
            Circle()
                .fill(p.color)
                .frame(width: p.size, height: p.size)
                .opacity(max(0, p.life / p.maxLife))
                .position(p.position)
        }
    }

    @ViewBuilder
    private var messageLayer: some View {
        if let m = engine.message {
            let age = engine.time - m.born
            if age < 1.2 {
                let pop = 0.6 + 0.4 * min(1, age / 0.15)
                let fade = age > 0.8 ? 1 - (age - 0.8) / 0.4 : 1
                let x = min(max(engine.cupX, 90), engine.size.width - 90)
                Text(m.text)
                    .font(.system(.title3, design: .rounded).weight(.heavy))
                    .foregroundStyle(m.isGood ? Palette.lime : Palette.coffee)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(m.isGood ? Palette.coffee : Palette.lavender))
                    .scaleEffect(pop)
                    .opacity(fade)
                    .position(x: x, y: engine.rimY + engine.cupHeight + 44 - CGFloat(age) * 20)
            }
        }
    }

    // Score and throws left. Sits on the right so the close button (added by the flow) stays clear.
    private var hud: some View {
        VStack {
            HStack(spacing: 10) {
                Spacer()
                StatPill(title: "SCORE", value: "\(engine.score)", highlighted: false)
                StatPill(title: "THROWS LEFT", value: "\(engine.attemptsLeft)", highlighted: engine.attemptsLeft == 1)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            Spacer()
        }
    }

    @ViewBuilder
    private var hint: some View {
        if (engine.beanState == .ready || engine.beanState == .returning) && !engine.isOver {
            let bob = CGFloat(sin(engine.time * 4)) * 5
            let counterH = engine.size.height - engine.startLineY
            VStack(spacing: 2) {
                if counterH > 120 {
                    Image(systemName: "chevron.compact.up")
                        .font(.title)
                        .offset(y: bob)
                }
                Text("Swipe up to toss!")
                    .font(.system(.headline, design: .rounded))
            }
            .foregroundStyle(Palette.coffee.opacity(0.75))
            .position(x: engine.size.width / 2, y: engine.startLineY + counterH * 0.8)
        }
    }

    // MARK: Cup (two layers so the bean can drop INTO it)

    @ViewBuilder
    private func cupLayer(front: Bool) -> some View {
        let w = engine.cupWidth
        let rimH = w * 0.3
        let bodyH = engine.cupHeight
        let totalH = rimH / 2 + bodyH
        let pulse = 1 + 0.12 * CGFloat(sin(engine.cupPulse * Double.pi))

        Group {
            if front {
                cupFront(w: w, rimH: rimH, bodyH: bodyH)
            } else {
                cupBack(w: w, rimH: rimH, bodyH: bodyH)
            }
        }
        .frame(width: w, height: totalH, alignment: .topLeading)
        .scaleEffect(pulse)
        .position(x: engine.cupX, y: engine.rimY - rimH / 2 + totalH / 2)
    }

    /// Handle + the dark coffee-filled opening.
    private func cupBack(w: CGFloat, rimH: CGFloat, bodyH: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            Circle()
                .stroke(Palette.cupEdge, lineWidth: w * 0.09)
                .frame(width: bodyH * 0.5, height: bodyH * 0.5)
                .offset(x: w * 0.78, y: rimH / 2 + bodyH * 0.15)
            Ellipse()
                .fill(RadialGradient(colors: [Palette.coffeeLight, Palette.coffee],
                                     center: .center, startRadius: 2, endRadius: w * 0.5))
                .frame(width: w, height: rimH)
            Ellipse()
                .stroke(Color.white, lineWidth: 4)
                .frame(width: w, height: rimH)
        }
    }

    /// The white body. Its top edge is the front of the rim, so it hides the bean once it sinks in.
    private func cupFront(w: CGFloat, rimH: CGFloat, bodyH: CGFloat) -> some View {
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
            .overlay(
                CupBodyShape(rimHeight: rimH)
                    .stroke(Palette.coffee.opacity(0.25), lineWidth: 2)
            )
            .frame(width: w, height: bodyH)
            .shadow(color: Palette.coffee.opacity(0.18), radius: 8, y: 6)
            .offset(y: rimH / 2)
    }
}
