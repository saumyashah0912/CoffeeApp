import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Tuning knobs
// Everything you might want to tweak lives here.
enum GameConfig {
    // Throwing
    static let minSwipeSpeed: CGFloat = 500        // points/second needed at the dashed line to throw
    static let throwScale: CGFloat = 0.7           // swipe speed -> launch speed (bigger = stronger throws)
    static let sidewaysScale: CGFloat = 1.0        // 1 = bean flies exactly in the swipe direction; lower = less sideways drift
    static let velocityWindow: TimeInterval = 0.1  // look at most 0.1s back for the swipe speed
    static let pauseGap: TimeInterval = 0.05       // a gap this long between touch events = a pause, ignore what came before
    static let referenceHeight: CGFloat = 800      // screen height the numbers above were tuned for

    // Physics (relative to screen height so every phone feels the same)
    static let gravityFactor: CGFloat = 2.6        // gravity = 2.6 screen heights / second²
    static let maxLaunchFactor: CGFloat = 2.6      // launch speed cap = 2.6 screen heights / second
    static let beanRadius: CGFloat = 15

    // Cup / difficulty
    static let baseCupSpeed: Double = 0.9          // radians/second of the cup's sine motion
    static let cupSpeedPerHit: Double = 0.12       // extra speed per successful throw
    static let maxCupSpeed: Double = 2.6
    static let cupShrinkPerHit: CGFloat = 0.025    // cup gets smaller every hit...
    static let minCupScale: CGFloat = 0.7          // ...but never below 70%
    static let hitForgiveness: CGFloat = 6         // extra points of horizontal leeway on the opening

    // Scoring: 5 throws, 10 points per catch, so the best possible score is 50
    static let pointsPerHit = 10
    static let maxAttempts = 5
}

// MARK: - Game engine (pure logic, no views)
// A plain class on purpose: the TimelineView redraws every frame, so we don't need
// @Published / ObservableObject. The view calls `update(date:size:)` once per frame.
final class GameEngine {

    enum BeanState { case ready, dragging, returning, flying, scoring }

    struct Particle: Identifiable {
        let id = UUID()
        var position: CGPoint
        var velocity: CGPoint
        var life: Double
        let maxLife: Double
        let color: Color
        let size: CGFloat
    }

    struct Message {
        let text: String
        let isGood: Bool
        let born: Double
    }

    // MARK: Score (read by the HUD)
    private(set) var score = 0
    private(set) var hits = 0
    private(set) var attemptsUsed = 0
    var attemptsLeft: Int { max(GameConfig.maxAttempts - attemptsUsed, 0) }
    /// True once the last throw has been judged and the bean is back at rest.
    var isOver: Bool { attemptsUsed >= GameConfig.maxAttempts && beanState == .ready }

    // MARK: Layout (derived from the screen size every frame)
    private(set) var size: CGSize = .zero
    var startLineY: CGFloat { size.height * 0.78 }
    var restingBeanY: CGFloat { startLineY + min((size.height - startLineY) * 0.4, 70) }   // below the line
    var rimY: CGFloat { min(max(size.height * 0.32, 150), startLineY - 120) }   // height of the cup opening
    var gravity: CGFloat { size.height * GameConfig.gravityFactor }

    // MARK: Cup
    private var cupPhase: Double = 0
    private(set) var cupX: CGFloat = 0
    private var prevCupX: CGFloat = 0
    private(set) var cupPulse: Double = 0          // 1 -> 0 after a hit (drives a little squash)
    private(set) var ringBorn: Double?             // time of last hit (drives the lime ring)

    var cupScale: CGFloat {
        max(GameConfig.minCupScale, 1 - GameConfig.cupShrinkPerHit * CGFloat(hits))
    }
    var cupWidth: CGFloat { min(size.width * 0.3, size.height * 0.26) * cupScale }
    var cupHeight: CGFloat { cupWidth * 0.85 }

    // MARK: Bean
    private(set) var beanState: BeanState = .ready
    private(set) var beanPos: CGPoint = .zero
    private var beanVel: CGPoint = .zero
    private var flightTime: Double = 0
    private var readyTime: Double = 0
    private var resolved = false       // has this throw already been judged (hit or miss)?
    private var shortMiss = false
    private var launchApexY: CGFloat = 0
    private var scoreT: Double = 0
    private var scoreOffsetX: CGFloat = 0

    var beanAngle: Double {
        (beanState == .flying || beanState == .scoring) ? flightTime * 420 : sin(time * 2) * 6
    }
    var beanScale: CGFloat {
        switch beanState {
        case .ready:
            let t = min(readyTime / 0.2, 1)
            return (0.3 + 0.7 * CGFloat(t * (2 - t))) * (1 + 0.03 * CGFloat(sin(time * 3)))
        case .dragging:
            return 1.15
        case .returning, .flying:
            return 1
        case .scoring:
            return 1 - 0.45 * CGFloat(min(scoreT / 0.3, 1))
        }
    }

    // MARK: Effects
    private(set) var particles: [Particle] = []
    private(set) var message: Message?
    private(set) var time: Double = 0

    // MARK: Internals
    private var lastDate: Date?
    private var samples: [(point: CGPoint, time: Date)] = []
    private var currentStart: CGPoint?          // where the current gesture began (identifies it)
    private var dragActive = false
    #if canImport(UIKit)
    private let impact = UIImpactFeedbackGenerator(style: .light)
    private let notifier = UINotificationFeedbackGenerator()
    #endif

    // MARK: - Frame update
    func update(date: Date, size newSize: CGSize) {
        guard newSize.width > 0, newSize.height > 0 else { return }

        if newSize != size {                 // first frame, or the device rotated
            size = newSize
            particles.removeAll()
            cupX = currentCupX()
            prevCupX = cupX
            resetBean()
        }

        guard let last = lastDate else { lastDate = date; return }
        lastDate = date

        // deltaTime: real elapsed time, clamped so a hiccup can't teleport the bean.
        let dt = min(max(date.timeIntervalSince(last), 0), 1.0 / 20.0)
        guard dt > 0 else { return }

        time += dt
        stepCup(dt)
        stepBean(dt)
        stepParticles(dt)
        cupPulse = max(0, cupPulse - dt * 3)
    }

    // MARK: - Cup motion
    private func currentCupX() -> CGFloat {
        let amplitude = max((size.width - cupWidth) / 2 - 16, 0)
        return size.width / 2 + amplitude * CGFloat(sin(cupPhase))
    }

    private func stepCup(_ dt: Double) {
        let omega = min(GameConfig.baseCupSpeed + GameConfig.cupSpeedPerHit * Double(hits),
                        GameConfig.maxCupSpeed)
        cupPhase += omega * dt              // accumulate phase so speed changes never cause jumps
        prevCupX = cupX
        cupX = currentCupX()
    }

    // MARK: - Bean physics
    private func resetBean() {
        beanState = .ready
        beanPos = CGPoint(x: size.width / 2, y: restingBeanY)
        beanVel = .zero
        flightTime = 0
        readyTime = 0
        resolved = false
        shortMiss = false
    }

    private func stepBean(_ dt: Double) {
        let d = CGFloat(dt)

        switch beanState {
        case .ready:
            readyTime += dt

        case .dragging:
            break                                   // the finger moves the bean (see dragChanged)

        case .returning:                            // spring back to the resting spot
            let k = CGFloat(min(1, dt * 16))
            let rest = CGPoint(x: size.width / 2, y: restingBeanY)
            beanPos.x += (rest.x - beanPos.x) * k
            beanPos.y += (rest.y - beanPos.y) * k
            if abs(rest.x - beanPos.x) < 1.5 && abs(rest.y - beanPos.y) < 1.5 { resetBean() }

        case .flying:
            flightTime += dt
            let previous = beanPos
            let previousVy = beanVel.y

            // Projectile motion: constant horizontal speed, constant downward acceleration.
            beanPos.x += beanVel.x * d
            beanPos.y += previousVy * d + 0.5 * gravity * d * d
            beanVel.y = previousVy + gravity * d

            // Reached the top of the arc without ever getting up to the cup's opening?
            if !resolved, previousVy < 0, beanVel.y >= 0, beanPos.y > rimY {
                resolved = true
                shortMiss = true
                registerMiss("Too short!")
            }

            // Did the bean just cross the opening's height while travelling DOWN?
            if !resolved, beanVel.y > 0, previous.y < rimY, beanPos.y >= rimY {
                let f = (rimY - previous.y) / (beanPos.y - previous.y)       // 0...1 within this frame
                let beanXAtCrossing = previous.x + (beanPos.x - previous.x) * f
                let cupXAtCrossing = prevCupX + (cupX - prevCupX) * f
                resolveCrossing(beanX: beanXAtCrossing, cupX: cupXAtCrossing)
            }

            // Fell out of view (or dropped back to the start after a short throw)? Reset.
            if beanState == .flying {
                let offScreen = beanPos.y > size.height + 40
                let backAtStart = shortMiss && beanVel.y > 0 && beanPos.y >= restingBeanY
                if offScreen || backAtStart { resetBean() }
            }

        case .scoring:
            scoreT += dt
            flightTime += dt
            let p = CGFloat(min(scoreT / 0.3, 1))
            beanPos.x = cupX + scoreOffsetX * (1 - p)          // drift to the centre, riding with the cup
            beanPos.y = rimY + p * cupHeight * 0.5             // sink into the cup
            if scoreT >= 0.3 { resetBean() }
        }
    }

    private func resolveCrossing(beanX: CGFloat, cupX cx: CGFloat) {
        resolved = true
        let dx = beanX - cx
        let halfOpening = cupWidth / 2 + GameConfig.hitForgiveness

        if abs(dx) <= halfOpening {
            registerHit(dx: dx, cupXAtHit: cx, beanX: beanX)
        } else if launchApexY < 0 {
            registerMiss("Too far!")
        } else {
            registerMiss(dx < 0 ? "Missed left!" : "Missed right!")
        }
    }

    // MARK: - Hit / miss
    // Every throw (hit or miss) is judged exactly once and uses up one attempt.
    private func registerHit(dx: CGFloat, cupXAtHit: CGFloat, beanX: CGFloat) {
        let perfect = abs(dx) <= cupWidth / 2 * 0.3
        hits += 1
        attemptsUsed += 1
        score += GameConfig.pointsPerHit

        beanState = .scoring
        scoreT = 0
        scoreOffsetX = beanX - cupXAtHit
        beanPos = CGPoint(x: beanX, y: rimY)

        show(perfect ? "Perfect! +\(GameConfig.pointsPerHit)" : "Nice shot! +\(GameConfig.pointsPerHit)", good: true)
        cupPulse = 1
        ringBorn = time
        spawnSplash()
        #if canImport(UIKit)
        notifier.notificationOccurred(.success)
        #endif
    }

    private func registerMiss(_ text: String) {
        attemptsUsed += 1
        show(text, good: false)
    }

    private func show(_ text: String, good: Bool) {
        message = Message(text: text, isGood: good, born: time)
    }

    // MARK: - Particles
    private func spawnSplash() {
        let palette: [Color] = [Palette.lime, Palette.coffeeLight, Palette.lavender, .white]
        for _ in 0..<22 {
            let angle = Double.random(in: (-150 * Double.pi / 180)...(-30 * Double.pi / 180))
            let speed = Double.random(in: 140...380)
            let life = Double.random(in: 0.5...0.9)
            particles.append(Particle(
                position: CGPoint(x: cupX + CGFloat.random(in: -cupWidth / 4...cupWidth / 4), y: rimY),
                velocity: CGPoint(x: cos(angle) * speed, y: sin(angle) * speed),
                life: life,
                maxLife: life,
                color: palette.randomElement() ?? Palette.lime,
                size: CGFloat.random(in: 5...10)))
        }
    }

    private func stepParticles(_ dt: Double) {
        let d = CGFloat(dt)
        for i in particles.indices {
            particles[i].velocity.y += 900 * d
            particles[i].position.x += particles[i].velocity.x * d
            particles[i].position.y += particles[i].velocity.y * d
            particles[i].life -= dt
        }
        particles.removeAll { $0.life <= 0 }
    }

    // MARK: - Swipe input
    // The bean rests BELOW the dashed line. The player drags it (it follows the finger) and it is
    // thrown the moment it reaches the line, using the finger's velocity at that moment:
    // speed -> strength, direction -> aim. Releasing early also throws if the flick is fast
    // enough; otherwise the bean springs back.

    func dragChanged(startLocation: CGPoint, location: CGPoint, time: Date) {
        if currentStart != startLocation {                      // a new gesture began
            currentStart = startLocation
            samples.removeAll()
            dragActive = startLocation.y > startLineY
                && attemptsUsed < GameConfig.maxAttempts        // no more throws once attempts run out
                && (beanState == .ready || beanState == .returning)
            if dragActive { beanState = .dragging }
        }
        guard dragActive, beanState == .dragging else { return }

        samples.append((point: location, time: time))
        if samples.count > 120 { samples.removeFirst() }

        // The bean follows the finger but can never go above the line by itself.
        let r = GameConfig.beanRadius
        beanPos.x = min(max(location.x, r), size.width - r)
        beanPos.y = min(max(location.y, startLineY), size.height - r)

        // Finger crossed the line: throw if it is moving fast enough and mostly upwards.
        if location.y <= startLineY {
            let v = releaseVelocity(endTime: time)
            if isValidThrow(v) {
                dragActive = false
                launch(velocity: v)
            }
        }
    }

    func dragEnded(endTime: Date) {
        defer { samples.removeAll(); currentStart = nil }
        guard dragActive, beanState == .dragging else { dragActive = false; return }
        dragActive = false

        let v = releaseVelocity(endTime: endTime)
        if isValidThrow(v) {
            launch(velocity: v)                                  // fast flick released before the line
        } else {
            if let start = currentStart, let last = samples.last, start.y - last.point.y > 20 {
                show("Swipe faster!", good: false)
            }
            beanState = .returning
        }
    }

    private func isValidThrow(_ v: CGPoint) -> Bool {
        -v.y >= GameConfig.minSwipeSpeed && -v.y > abs(v.x)      // fast enough AND mostly upwards
    }

    /// Finger velocity in points/second, measured over the recent stretch of ACTUAL movement.
    /// Walks backwards through the samples and stops at a pause (a long gap between samples),
    /// so time spent holding the bean still before the swipe never dilutes the speed.
    private func releaseVelocity(endTime: Date) -> CGPoint {
        guard samples.count >= 2, let last = samples.last else { return .zero }

        // Finger stopped moving before lifting? Then it is not a flick.
        if endTime.timeIntervalSince(last.time) > 0.15 { return .zero }

        var oldest = samples.count - 2                       // always use at least the last pair
        while oldest > 0 {
            let span = last.time.timeIntervalSince(samples[oldest].time)
            let gap = samples[oldest].time.timeIntervalSince(samples[oldest - 1].time)
            let tooShortToTrust = span < 0.02                // 2 events a few ms apart = noisy
            let stillMoving = gap <= GameConfig.pauseGap && span + gap <= GameConfig.velocityWindow
            if tooShortToTrust || stillMoving { oldest -= 1 } else { break }
        }

        let ref = samples[oldest]
        let dt = last.time.timeIntervalSince(ref.time)
        guard dt > 0.001 else { return .zero }

        return CGPoint(x: (last.point.x - ref.point.x) / CGFloat(dt),
                       y: (last.point.y - ref.point.y) / CGFloat(dt))
    }

    private func launch(velocity: CGPoint) {
        let scale = GameConfig.throwScale * size.height / GameConfig.referenceHeight
        var vx = velocity.x * scale * GameConfig.sidewaysScale
        var vy = velocity.y * scale                              // negative = upwards

        // Cap the total launch speed but keep the direction.
        let speed = hypot(vx, vy)
        let maxSpeed = GameConfig.maxLaunchFactor * size.height
        if speed > maxSpeed {
            vx *= maxSpeed / speed
            vy *= maxSpeed / speed
        }

        beanVel = CGPoint(x: vx, y: vy)
        beanState = .flying
        flightTime = 0
        resolved = false
        shortMiss = false
        launchApexY = beanPos.y - (vy * vy) / (2 * gravity)      // h = v² / 2g
        #if canImport(UIKit)
        impact.impactOccurred()
        #endif
    }
}
