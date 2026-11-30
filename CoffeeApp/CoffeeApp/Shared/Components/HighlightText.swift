import SwiftUI

// A heading word on a lime "highlighter" pill, like "yours." on the onboarding screen.
struct HighlightText: View {
    var text: String
    var size: CGFloat

    var body: some View {
        Text(text)
            .headingStyle(size)
            .foregroundColor(.ink)
            .padding(.horizontal, size * 0.28)
            .padding(.vertical, size * 0.02)
            .background(Color.lime)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.32))
            .rotationEffect(.degrees(-1.5))
    }
}

// A thin dashed line, used between rows of the bill and the order summary.
struct DashedDivider: View {
    var body: some View {
        Line()
            .stroke(Color.ink.opacity(0.18), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
            .frame(height: 1)
    }

    private struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: 0, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.width, y: rect.midY))
            return path
        }
    }
}
