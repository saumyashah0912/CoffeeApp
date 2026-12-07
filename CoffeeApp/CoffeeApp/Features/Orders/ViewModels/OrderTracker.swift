import SwiftUI
import Combine
import Supabase

// Keeps one order up to date on the "order placed" screen.
// The database decides when an order becomes "delivered". The app only asks again every 10 seconds.
@MainActor
class OrderTracker: ObservableObject {
    @Published var order: Order

    init(order: Order) {
        self.order = order
    }

    // Reads this order again (its items stay the same).
    func refresh() async {
        do {
            var latest: Order = try await supabase
                .from("orders")
                .select()
                .eq("id", value: order.id.uuidString)
                .single()
                .execute()
                .value
            latest.items = order.items
            latest.couponRequested = order.couponRequested
            order = latest
        } catch {
            print("refresh order error: \(error)")
        }
    }

    // Checks every 10 seconds until the order is delivered.
    // It stops by itself when the screen goes away (the task is cancelled).
    func keepRefreshing() async {
        while !order.isDelivered {
            try? await Task.sleep(for: .seconds(10))
            if Task.isCancelled { return }
            await refresh()
        }
    }
}
