import SwiftUI
import Combine
import Supabase

// Loads the user's recent orders for the Profile screen.
@MainActor
class ProfileViewModel: ObservableObject {
    @Published var orders: [Order] = []

    func loadOrders(userId: UUID?) async {
        guard let userId = userId else { return }

        do {
            orders = try await supabase
                .from("orders")
                .select()
                .eq("user_id", value: userId.uuidString)
                .order("created_at", ascending: false)
                .limit(5)
                .execute()
                .value
        } catch {
            print("loadOrders error: \(error)")
        }
    }
}
