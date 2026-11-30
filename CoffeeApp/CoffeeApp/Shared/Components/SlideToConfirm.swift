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

// The small dark rocket drawn on the handle (pointing right, with a red fin).
struct RocketIcon: View {
    var body: some View {
        ZStack {
            // fins
            Triangle()
                .fill(Color.tomato)
                .frame(width: 12, height: 20)
                .offset(x: -3)
            // body
            Capsule()
                .fill(Color.ink)
                .frame(width: 22, height: 12)
            // nose
            Triangle()
                .fill(Color.ink)
                .frame(width: 8, height: 12)
                .rotationEffect(.degrees(90))
                .offset(x: 13)
            // window
            Circle()
                .fill(Color.lime)
                .frame(width: 5, height: 5)
                .offset(x: 2)
        }
        .frame(width: 30, height: 24)
    }

    private struct Triangle: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
            return path
        }
    }
}
