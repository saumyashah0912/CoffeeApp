import SwiftUI

// Decides which screen to show first:
// 1. while we check for a saved login -> a small loading spinner
// 2. logged in -> the main app
// 3. not logged in -> onboarding, then login
struct RootView: View {
    @EnvironmentObject var session: SessionViewModel
    @State var showLogin = false

    var body: some View {
        Group {
            if session.isChecking {
                ZStack {
                    Color.appBackground.ignoresSafeArea()
                    ProgressView()
                }
            } else if session.isLoggedIn {
                MainTabView()
            } else if showLogin {
                LoginView(showLogin: $showLogin)
            } else {
                OnboardingView(showLogin: $showLogin)
            }
        }
        .task {
            await session.checkSession()
        }
    }
}
