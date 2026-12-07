import SwiftUI
import Combine
import Supabase

// The menu, loaded from the "products" table. One copy is shared by the whole app
// (see CoffeeApp.swift), so Home, Menu, Cart and Orders all use the same products.
@MainActor
class ProductStore: ObservableObject {
    @Published var products: [Product] = []
    @Published var isLoading = false
    @Published var errorMessage = ""

    func load() async {
        isLoading = true
        errorMessage = ""
        defer { isLoading = false }

        do {
            products = try await supabase
                .from("products")
                .select()
                .eq("is_available", value: true)
                .order("sort_order")
                .execute()
                .value
        } catch {
            errorMessage = error.friendlyMessage
            print("load products error: \(error)")
        }
    }

    // Look up a product by its id, for example "cappuccino"
    func find(_ id: String) -> Product? {
        return products.first { $0.id == id }
    }
}
