import SwiftUI

// Second step of login: type the 6-digit code that arrived by SMS.
struct OTPView: View {
    @ObservedObject var viewModel: LoginViewModel
    @EnvironmentObject var session: SessionViewModel

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            ZStack {
                Circle().fill(Color.tileLilac)
                Image(systemName: "message")
                    .font(.system(size: 52, weight: .regular))
                    .foregroundColor(.ink)
            }
            .frame(width: 136, height: 136)

            Text("check your texts")
                .font(.heading(36)).tracking(-1.08)
                .foregroundColor(.ink)
                .multilineTextAlignment(.center)
                .padding(.top, 24)

            Text("We sent a 6-digit code to +91 \(viewModel.phone).")
                .font(.dm(15))
                .foregroundColor(.mutedText)
                .multilineTextAlignment(.center)
                .padding(.top, 10)

            InputField(label: "6-digit code", placeholder: "123456", text: $viewModel.code, keyboard: .numberPad)
                .padding(.top, 28)
                .onChange(of: viewModel.code) { _, newValue in
                    let cleaned = viewModel.digitsOnly(newValue, limit: 6)   // only 6 digits
                    if cleaned != newValue { viewModel.code = cleaned }
                }

            if viewModel.errorMessage != "" {
                Text(viewModel.errorMessage)
                    .font(.dm(13))
                    .foregroundColor(.red)
                    .padding(.top, 12)
            }

            PrimaryButton(title: "verify", isEnabled: viewModel.canVerify, isLoading: viewModel.isLoading) {
                Task {
                    let worked = await viewModel.verifyCode()
                    if worked {
                        // this makes the app switch to the main screens
                        await session.checkSession()
                    }
                }
            }
            .padding(.top, 24)

            Button {
                Task {
                    await viewModel.sendCode()
                }
            } label: {
                Text("send the code again")
                    .font(.dm(14, .bold))
                    .foregroundColor(.ink)
                    .underline()
                    .frame(minHeight: 44)
            }
            .padding(.top, 8)

            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 56)
        .padding(.bottom, 24)
    }
}
