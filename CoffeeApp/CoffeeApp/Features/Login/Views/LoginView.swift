import SwiftUI

// Login screen: phone number + name.
// After the code is sent, we show the OTPView instead.
struct LoginView: View {
    @StateObject var viewModel = LoginViewModel()
    @Binding var showLogin: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.appBackground.ignoresSafeArea()

            if viewModel.codeSent {
                OTPView(viewModel: viewModel)
            } else {
                phoneStep
            }

            backButton
        }
    }

    // arrow in the top left corner
    var backButton: some View {
        Button {
            if viewModel.codeSent {
                viewModel.codeSent = false      // go back to the phone step
                viewModel.code = ""
                viewModel.errorMessage = ""
            } else {
                showLogin = false               // go back to onboarding
            }
        } label: {
            Image(systemName: "arrow.left")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.ink)
                .frame(width: 48, height: 48)
                .background(Color.white)
                .clipShape(Circle())
        }
        .padding(.leading, 20)
        .padding(.top, 8)
    }

    // everything is centred on the screen
    var phoneStep: some View {
        VStack(spacing: 0) {
            Spacer()

            ZStack {
                Circle().fill(Color.tileMint)
                // little phone with a lime screen and a chat bubble
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.cream)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.ink, lineWidth: 3))
                    .frame(width: 44, height: 72)
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.lime)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.ink, lineWidth: 2))
                    .frame(width: 30, height: 34)
                    .offset(y: -4)
                Image(systemName: "ellipsis")
                    .font(.system(size: 14, weight: .heavy))
                    .foregroundColor(.ink)
                    .offset(y: -4)
                Capsule()
                    .fill(Color.tomato)
                    .frame(width: 16, height: 4)
                    .offset(y: 20)
                Image(systemName: "sparkle")
                    .font(.system(size: 22))
                    .foregroundColor(.tomato)
                    .offset(x: -52, y: 40)
                Image(systemName: "sparkle")
                    .font(.system(size: 24))
                    .foregroundColor(.ink)
                    .offset(x: 50, y: -48)
            }
            .frame(width: 136, height: 136)

            HStack(spacing: 8) {
                Text("hey, let's get")
                    .font(.heading(34)).tracking(-1.02)
                    .foregroundColor(.ink)
                HighlightText(text: "you in", size: 34)
            }
            .minimumScaleFactor(0.8)
            .lineLimit(1)
            .padding(.top, 24)

            Text("Add your number and name, that's all we need.")
                .font(.dm(15))
                .foregroundColor(.mutedText)
                .multilineTextAlignment(.center)
                .padding(.top, 10)

            VStack(spacing: 12) {
                InputField(label: "mobile number", placeholder: "98765 43210", text: $viewModel.phone, prefix: "+91", keyboard: .numberPad)
                InputField(label: "your name", placeholder: "What should we call you?", text: $viewModel.name)
            }
            .padding(.top, 28)
            .onChange(of: viewModel.phone) { _, newValue in
                let cleaned = viewModel.digitsOnly(newValue, limit: 10)   // only 10 digits
                if cleaned != newValue { viewModel.phone = cleaned }
            }

            if viewModel.errorMessage != "" {
                Text(viewModel.errorMessage)
                    .font(.dm(13))
                    .foregroundColor(.red)
                    .padding(.top, 12)
            }

            PrimaryButton(title: "continue", isEnabled: viewModel.canContinue, isLoading: viewModel.isLoading) {
                Task {
                    await viewModel.sendCode()
                }
            }
            .padding(.top, 24)

            Text("By continuing you agree to our terms & privacy policy.")
                .font(.dm(12))
                .foregroundColor(.mutedText)
                .multilineTextAlignment(.center)
                .padding(.top, 16)

            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 56)
        .padding(.bottom, 24)
    }
}
