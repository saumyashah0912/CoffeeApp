import SwiftUI

// A white rounded text box with a small label on top.
// "prefix" is optional text shown before the typing area, for example "+91".
struct InputField: View {
    var label: String
    var placeholder: String
    @Binding var text: String
    var prefix: String = ""
    var keyboard: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label.uppercased())
                .font(.dm(12, .bold))
                .foregroundColor(.mutedText)
                .padding(.leading, 6)

            HStack(spacing: 10) {
                if prefix != "" {
                    Text(prefix)
                        .font(.dm(14, .bold))
                        .foregroundColor(.ink)
                        .padding(.horizontal, 10)
                        .frame(height: 30)
                        .background(Color.appBackground)
                        .clipShape(Capsule())
                }

                TextField(placeholder, text: $text)
                    .keyboardType(keyboard)
                    .font(.dm(17, .bold))
                    .foregroundColor(.ink)
            }
            .padding(.horizontal, 18)
            .frame(height: 56)
            .background(Color.white)
            .clipShape(Capsule())
        }
    }
}
