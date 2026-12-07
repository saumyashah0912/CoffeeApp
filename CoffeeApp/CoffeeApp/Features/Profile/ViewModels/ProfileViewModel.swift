import SwiftUI
import Combine
import Supabase

// Loads the user's recent orders (and what was in them) for the Profile screen.
@MainActor
class ProfileViewModel: ObservableObject {
    @Published var orders: [Order] = []

    // The 20 newest orders. The items of each order are the cart lines that were bought in it.
    func loadOrders(userId: UUID?) async {
        guard let userId = userId else { return }

        do {
            var loaded: [Order] = try await supabase
                .from("orders")
                .select()
                .eq("user_id", value: userId.uuidString)
                .order("placed_at", ascending: false)
                .limit(20)
                .execute()
                .value

            if !loaded.isEmpty {
                let lines: [CartItem] = try await supabase
                    .from("cart_items")
                    .select("*, products(*)")
                    .in("order_id", values: loaded.map { $0.id.uuidString })
                    .execute()
                    .value

                for index in loaded.indices {
                    loaded[index].items = lines.filter { $0.orderId == loaded[index].id }
                }
            }
            orders = loaded
        } catch {
            print("loadOrders error: \(error)")
        }
    }

    // Reads the orders again every 10 seconds, so "On the way" turns into "Delivered" by itself.
    // It stops when the screen goes away (the task is cancelled).
    func keepRefreshing(userId: UUID?) async {
        while !Task.isCancelled {
            await loadOrders(userId: userId)
            try? await Task.sleep(for: .seconds(10))
        }
    }
}
