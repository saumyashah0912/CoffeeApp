import SwiftUI

// "Slide to ..." control. Drag the rocket all the way to the right.
// The track starts black, a green fill follows the rocket, and a flame trails it.
// "highlight" is an optional part of the text shown in green (the price on the cart).
// "arrows" is how many > signs sit after the text.
// "onComplete" runs once when the user slides far enough.
struct SlideToConfirm: View {
    var title: String
    var highlight: String = ""
    var arrows: Int = 3
    var doneTitle: String = "done!"
    var onComplete: () -> Void

    @State var offset: CGFloat = 0
    @State var isDragging = false
    @State var isDone = false

    let handleSize: CGFloat = 48
    let edgePadding: CGFloat = 8

    var body: some View {
        GeometryReader { geometry in
            let maxOffset = geometry.size.width - handleSize - edgePadding * 2
            let progress = maxOffset > 0 ? offset / maxOffset : 0
            let flameWidth = 30 + progress * 80

            ZStack(alignment: .leading) {
                // black track
                Capsule().fill(Color.ink)

                // green fill that follows the rocket
                Capsule()
                    .fill(Color.lime)
                    .frame(width: offset + handleSize + edgePadding * 2)

                // text fades away while sliding
                label
                    .frame(maxWidth: .infinity)
                    .padding(.leading, 40)
                    .opacity(isDone ? 1 : 1 - Double(progress) * 2.6)

                // flame behind the rocket
                if isDragging || isDone {
                    Capsule()
                        .fill(LinearGradient(colors: [Color.tomato.opacity(0), Color.tomato, Color.orange],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: flameWidth, height: 22)
                        .offset(x: edgePadding + offset + handleSize / 2 - flameWidth)
                }

                // the rocket handle
                RocketIcon()
                    .frame(width: handleSize, height: handleSize)
                    .background(Color.cream)
                    .clipShape(Circle())
                    .offset(x: edgePadding + offset)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                if isDone { return }
                                isDragging = true
                                offset = min(max(0, value.translation.width), maxOffset)
                            }
                            .onEnded { _ in
                                isDragging = false
                                if isDone { return }
                                if offset > maxOffset * 0.88 {
                                    finish(maxOffset: maxOffset)
                                } else {
                                    withAnimation(.easeOut(duration: 0.25)) {
                                        offset = 0
                                    }
                                }
                            }
                    )
            }
            .clipShape(Capsule())
        }
        .frame(height: 64)
    }

    // "slide to pay ₹680 >>"
    var label: some View {
        HStack(spacing: 6) {
            if isDone {
                Text(doneTitle)
                    .foregroundColor(Color.ink)
            } else {
                Text(title).foregroundColor(Color.cream)
                if highlight != "" {
                    Text(highlight).foregroundColor(Color.lime)
                }
                Text(String(repeating: ">", count: arrows))
                    .foregroundColor(Color.cream)
                    .padding(.leading, 4)
            }
        }
        .font(.dm(15, .bold))
    }

    func finish(maxOffset: CGFloat) {
        withAnimation(.easeOut(duration: 0.2)) {
            offset = maxOffset
        }
        isDone = true
        onComplete()

        // put the rocket back after a moment so it can be used again
        Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            isDone = false
            withAnimation(.easeOut(duration: 0.25)) {
                offset = 0
            }
        }
    }
}

// The little rocket on the handle, pointing right: white body with a red nose cone,
// a round window, two swept-back red fins and an engine nozzle, all with ink outlines.
// Every shape is drawn in the same 36 x 24 box, using 0...1 coordinates.
struct RocketIcon: View {
    private let width: CGFloat = 36
    private let height: CGFloat = 24

    var body: some View {
        ZStack {
            // fins (behind the body): one on top, the same one flipped below
            finView
            finView.scaleEffect(CGSize(width: 1, height: -1))

            // engine nozzle at the tail
            NozzleShape().fill(Color.ink)

            // body
            BodyShape().fill(Color.white)

            // red nose cone: the same body shape, only the front part shows
            BodyShape()
                .fill(Color.tomato)
                .mask(
                    HStack(spacing: 0) {
                        Color.clear.frame(width: width * 0.70)
                        Color.black
                    }
                )

            // a thin stripe near the tail
            Rectangle()
                .fill(Color.tileLilac)
                .frame(width: 4, height: height * 0.52)
                .offset(x: -width * 0.20)

            // outline of the body
            BodyShape().stroke(Color.ink, style: StrokeStyle(lineWidth: 1.4, lineJoin: .round))

            // round window
            Circle()
                .fill(Color.lime)
                .overlay(Circle().stroke(Color.ink, lineWidth: 1.3))
                .frame(width: 8, height: 8)
                .offset(x: width * 0.06)
        }
        .frame(width: width, height: height)
    }

    // one fin with its outline
    private var finView: some View {
        ZStack {
            FinShape().fill(Color.tomato)
            FinShape().stroke(Color.ink, style: StrokeStyle(lineWidth: 1.2, lineJoin: .round))
        }
    }

    // a point inside the rect, using 0...1 coordinates
    private static func point(_ x: CGFloat, _ y: CGFloat, in rect: CGRect) -> CGPoint {
        return CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
    }

    // the rocket body: flat tail, long curved nose
    private struct BodyShape: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: RocketIcon.point(0.20, 0.24, in: rect))
            path.addLine(to: RocketIcon.point(0.52, 0.24, in: rect))
            path.addQuadCurve(to: RocketIcon.point(1.0, 0.50, in: rect),
                              control: RocketIcon.point(0.86, 0.24, in: rect))
            path.addQuadCurve(to: RocketIcon.point(0.52, 0.76, in: rect),
                              control: RocketIcon.point(0.86, 0.76, in: rect))
            path.addLine(to: RocketIcon.point(0.20, 0.76, in: rect))
            path.closeSubpath()
            return path
        }
    }

    // the top fin, swept back
    private struct FinShape: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: RocketIcon.point(0.50, 0.26, in: rect))
            path.addLine(to: RocketIcon.point(0.28, 0.02, in: rect))
            path.addLine(to: RocketIcon.point(0.12, 0.02, in: rect))
            path.addLine(to: RocketIcon.point(0.22, 0.30, in: rect))
            path.closeSubpath()
            return path
        }
    }

    // the engine nozzle: a small trapezoid behind the body
    private struct NozzleShape: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: RocketIcon.point(0.21, 0.34, in: rect))
            path.addLine(to: RocketIcon.point(0.07, 0.28, in: rect))
            path.addLine(to: RocketIcon.point(0.07, 0.72, in: rect))
            path.addLine(to: RocketIcon.point(0.21, 0.66, in: rect))
            path.closeSubpath()
            return path
        }
    }
}
