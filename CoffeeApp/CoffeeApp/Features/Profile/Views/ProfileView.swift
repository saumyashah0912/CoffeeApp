import SwiftUI

// Profile is a stack of white cards on the cream background.
// It is opened from the avatar, so it is not part of the tab bar.
// The system back button ("Home") stays, and the big "Profile" title is our own text.
struct ProfileView: View {
    @StateObject var viewModel = ProfileViewModel()
    @EnvironmentObject var session: SessionViewModel
    @EnvironmentObject var cart: CartViewModel
    @Environment(\.scenePhase) var scenePhase

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Profile")
                    .font(.dm(28, .heavy))
                    .foregroundColor(.ink)
                    .padding(.top, 4)

                // tapping the user card opens the personal info page
                NavigationLink {
                    PersonalInfoView()
                } label: {
                    userCard
                }
                .buttonStyle(.plain)
                .padding(.top, 14)

                recentOrders
                    .padding(.top, 22)

                sectionLabel("ACCOUNT")
                    .padding(.top, 22)
                card {
                    linkRow(icon: "heart", title: "Favourites", message: "Favourites are coming soon.")
                    rowDivider
                    linkRow(icon: "creditcard", title: "Payment methods", message: "Payment methods are coming soon.")
                    rowDivider
                    linkRow(icon: "bell", title: "Notifications", message: "Notifications are coming soon.")
                    rowDivider
                    linkRow(icon: "mappin.and.ellipse", title: "Store locations", message: "Store locations are coming soon.")
                }

                sectionLabel("SUPPORT")
                    .padding(.top, 22)
                card {
                    linkRow(icon: "questionmark.circle", title: "Help & support", message: "Help & support is coming soon.")
                    rowDivider
                    linkRow(icon: "doc.text", title: "Terms & privacy", message: "Terms & privacy is coming soon.")
                }

                Button {
                    Task {
                        await session.logout()
                        cart.clear()        // the next person to log in must not see this cart
                    }
                } label: {
                    Text("Log out")
                        .font(.dm(16, .bold))
                        .foregroundColor(.tomato)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 28))
                }
                .padding(.top, 22)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground)
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("")
        .tint(Color.ink)
        .task {
            await viewModel.keepRefreshing(userId: session.currentUser?.id, limit: 2)   // only the 2 newest
        }
        // when the app comes back to the front, check the orders straight away
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task {
                    await viewModel.loadOrders(userId: session.currentUser?.id, limit: 2)
                }
            }
        }
    }

    // MARK: - Pieces of the screen

    // name and phone number
    var userCard: some View {
        HStack(spacing: 14) {
            Text(session.currentUser?.initials ?? "")
                .font(.dm(20, .bold))
                .foregroundColor(.ink)
                .frame(width: 60, height: 60)
                .background(Color.tileLilac)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(session.currentUser?.name ?? "")
                    .font(.dm(18, .bold))
                    .foregroundColor(.ink)
                Text(formattedPhone)
                    .font(.dm(14))
                    .foregroundColor(.mutedText)
            }
            Spacer()
            chevron
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    // "+919876543210" -> "+91 98765 43210"
    var formattedPhone: String {
        let phone = session.currentUser?.phone ?? ""
        guard phone.hasPrefix("+91"), phone.count == 13 else { return phone }
        let digits = phone.dropFirst(3)
        return "+91 \(digits.prefix(5)) \(digits.suffix(5))"
    }

    var recentOrders: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                sectionLabel("RECENT ORDERS")
                Spacer()
                if !viewModel.orders.isEmpty {
                    // opens the list of every order so far
                    NavigationLink {
                        AllOrdersView()
                    } label: {
                        Text("See all")
                            .font(.dm(12, .medium))
                            .foregroundColor(.ink)
                            .underline()
                    }
                }
            }

            card {
                if viewModel.orders.isEmpty {
                    Text("No orders yet.")
                        .font(.dm(15))
                        .foregroundColor(.mutedText)
                        .padding(16)
                } else {
                    ForEach(Array(viewModel.orders.enumerated()), id: \.element.id) { index, order in
                        if index > 0 {
                            rowDivider
                        }
                        OrderRow(order: order)
                    }
                }
            }
        }
    }

    func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.dm(11, .medium))
            .foregroundColor(.mutedText)
            .tracking(0.4)
            .padding(.leading, 6)
            .padding(.bottom, 6)
    }

    func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    var rowDivider: some View {
        Divider().padding(.leading, 16)
    }

    var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(.mutedText.opacity(0.7))
    }

    func linkRow(icon: String, title: String, message: String) -> some View {
        NavigationLink {
            Text(message)
                .font(.dm(16))
                .foregroundColor(.mutedText)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.appBackground)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .frame(width: 22)
                Text(title)
                    .font(.dm(15, .medium))
                Spacer()
                chevron
            }
            .foregroundColor(.ink)
            .padding(.horizontal, 16)
            .frame(height: 50)
        }
    }
}
