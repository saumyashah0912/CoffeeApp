import SwiftUI

// The round avatar with the user's initials (top right on Home and Menu).
// Tapping it opens the Profile screen.
struct AvatarLink: View {
    @EnvironmentObject var session: SessionViewModel

    var body: some View {
        NavigationLink {
            ProfileView()
        } label: {
            Text(session.currentUser?.initials ?? "")
                .font(.dm(15, .bold))
                .foregroundColor(.ink)
                .frame(width: 48, height: 48)
                .background(Color.tileLilac)
                .clipShape(Circle())
        }
    }
}
