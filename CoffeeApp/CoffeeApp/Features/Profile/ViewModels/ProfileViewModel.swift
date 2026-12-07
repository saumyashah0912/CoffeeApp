import SwiftUI
import Combine
import Supabase

// Loads the user's recent orders (and what was in them) for the Profile screen.
@MainActor
class ProfileViewModel: ObservableObject {
    @Published var orders: [Order] = []

    // The newest orders (only `limit` of them, or all of them when limit is nil).
    // The items of each order are the cart lines that were bought in it.
    func loadOrders(userId: UUID?, limit: Int? = nil) async {
        guard let userId = userId else { return }

        do {
            var query = supabase
                .from("orders")
                .select()
                .eq("user_id", value: userId.uuidString)
                .order("placed_at", ascending: false)
            if let limit = limit {
                query = query.limit(limit)
            }
            var loaded: [Order] = try await query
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
    func keepRefreshing(userId: UUID?, limit: Int? = nil) async {
        while !Task.isCancelled {
            await loadOrders(userId: userId, limit: limit)
            try? await Task.sleep(for: .seconds(10))
        }
    }
}
