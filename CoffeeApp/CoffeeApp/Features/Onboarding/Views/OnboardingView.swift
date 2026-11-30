import SwiftUI

// First screen. The user slides the rocket to start.
// A yellow poster with the mascot on top, and a cream sheet with the text and slider below it.
struct OnboardingView: View {
    @Binding var showLogin: Bool

    var body: some View {
        VStack(spacing: 0) {
            poster
            bottomSheet
        }
        .background(Color.appBackground.ignoresSafeArea())
        .background(alignment: .top) {
            // keeps the yellow going behind the status bar
            Color.tileYellow.ignoresSafeArea(edges: .top).frame(height: 200)
        }
    }

    // mascot on a pale circle, on the yellow background
    var poster: some View {
        ZStack {
            Color.tileYellow

            GeometryReader { geometry in
                let diameter = min(geometry.size.width - 32, geometry.size.height - 20)

                ZStack {
                    Circle().fill(Color.white.opacity(0.45))
                    Image("mascot")
                        .resizable()
                        .scaledToFit()
                        .blendMode(.multiply)
                        .clipShape(Circle())
                }
                .frame(width: diameter, height: diameter)
                .position(x: geometry.size.width / 2, y: geometry.size.height / 2 - 10)

                Image(systemName: "sparkle")
                    .font(.system(size: 30))
                    .foregroundColor(.white)
                    .shadow(color: .ink, radius: 0, x: 1, y: 1)
                    .position(x: 36, y: 40)
                Image(systemName: "sparkle")
                    .font(.system(size: 26))
                    .foregroundColor(.lime)
                    .shadow(color: .ink, radius: 0, x: 1, y: 1)
                    .position(x: geometry.size.width - 36, y: geometry.size.height * 0.45)
                Image(systemName: "sparkle")
                    .font(.system(size: 16))
                    .foregroundColor(.tomato)
                    .position(x: 52, y: geometry.size.height - 70)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // the cream sheet with rounded top corners that overlaps the poster
    var bottomSheet: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("coffee, but")
                .font(.heading(42)).tracking(-1.26)
                .foregroundColor(.ink)
            HStack(spacing: 8) {
                Text("make it")
                    .font(.heading(42)).tracking(-1.26)
                    .foregroundColor(.ink)
                HighlightText(text: "yours.", size: 42)
            }

            Text("Your drink, your way, zero queue.")
                .font(.dm(16))
                .foregroundColor(.mutedText)
                .padding(.top, 14)

            SlideToConfirm(title: "slide to start", arrows: 3) {
                showLogin = true
            }
            .padding(.top, 28)

            Button {
                showLogin = true
            } label: {
                HStack(spacing: 4) {
                    Text("already have an account?")
                        .foregroundColor(.mutedText)
                    Text("log in")
                        .font(.dm(14, .bold))
                        .underline()
                        .foregroundColor(.ink)
                }
                .font(.dm(14))
                .frame(maxWidth: .infinity, minHeight: 44)
            }
            .padding(.top, 6)
        }
        .padding(.horizontal, 24)
        .padding(.top, 28)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            UnevenRoundedRectangle(topLeadingRadius: 40, topTrailingRadius: 40)
                .fill(Color.appBackground)
        )
        .padding(.top, -40)
    }
}
