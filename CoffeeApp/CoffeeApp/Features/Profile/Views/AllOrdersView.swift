import SwiftUI

// Every order the customer has placed so far, newest first.
// Opened from "See all" on the Profile screen.
struct AllOrdersView: View {
    @StateObject var viewModel = ProfileViewModel()
    @EnvironmentObject var session: SessionViewModel
    @Environment(\.scenePhase) var scenePhase

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("All orders")
                    .font(.dm(28, .heavy))
                    .foregroundColor(.ink)
                    .padding(.top, 4)
                    .padding(.bottom, 14)

                VStack(spacing: 0) {
                    if viewModel.orders.isEmpty {
                        Text("No orders yet.")
                            .font(.dm(15))
                            .foregroundColor(.mutedText)
                            .padding(16)
                    } else {
                        ForEach(Array(viewModel.orders.enumerated()), id: \.element.id) { index, order in
                            if index > 0 {
                                Divider().padding(.leading, 16)
                            }
                            OrderRow(order: order)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 24))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground)
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("")
        .tint(Color.ink)
        // load every order, and keep the status fresh while this screen is open
        .task {
            await viewModel.keepRefreshing(userId: session.currentUser?.id)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task {
                    await viewModel.loadOrders(userId: session.currentUser?.id)
                }
            }
        }
    }
}
