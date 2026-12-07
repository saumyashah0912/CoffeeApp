import SwiftUI
import Combine

// Search and category filter for the Menu screen.
class MenuViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var selectedCategory = "All"

    let categories = ["All", "Hot", "Iced", "Cold brew", "Snacks"]

    // the products to show, after applying the category and the search
    func filteredProducts(from products: [Product]) -> [Product] {
        return products.filter { product in
            let matchesCategory = selectedCategory == "All" || product.category == selectedCategory
            let matchesSearch = searchText.isEmpty || product.name.lowercased().contains(searchText.lowercased())
            return matchesCategory && matchesSearch
        }
    }
}
