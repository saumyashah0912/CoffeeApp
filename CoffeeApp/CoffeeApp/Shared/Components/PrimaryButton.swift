import SwiftUI

// The big black pill button with the green arrow circle.
// Greys out when isEnabled is false and shows a spinner while isLoading is true.
struct PrimaryButton: View {
    var title: String
    var isEnabled: Bool = true
    var isLoading: Bool = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.dm(17, .bold))
                Spacer()
                ZStack {
                    Circle()
                        .fill(isEnabled ? Color.lime : Color.white.opacity(0.6))
                    if isLoading {
                        ProgressView().tint(Color.ink)
                    } else {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(isEnabled ? Color.ink : Color.mutedText.opacity(0.7))
                    }
                }
                .frame(width: 44, height: 44)
            }
            .foregroundColor(isEnabled ? Color.cream : Color.mutedText.opacity(0.7))
            .padding(.leading, 28)
            .padding(.trailing, 8)
            .frame(height: 60)
            .background(isEnabled ? Color.ink : Color(hex: "E6DDD0"))
            .clipShape(Capsule())
        }
        .disabled(!isEnabled || isLoading)
    }
}
