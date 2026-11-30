import SwiftUI

struct MenuView: View {
    @StateObject var viewModel = MenuViewModel()

    let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                header
                searchBar
                categoryChips
                productGrid
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 16)
        }
        .background(Color.appBackground)
        .navigationTitle("Menu")
        .toolbar(.hidden, for: .navigationBar)
    }

    var header: some View {
        HStack {
            Text("the menu")
                .font(.heading(36)).tracking(-1.08)
                .foregroundColor(.ink)
            Spacer()
            AvatarLink()
        }
    }

    var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.ink)
            TextField("Search coffee, snacks...", text: $viewModel.searchText)
                .font(.dm(15))
        }
        .padding(.horizontal, 18)
        .frame(height: 52)
        .background(Color.white)
        .clipShape(Capsule())
    }

    var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(viewModel.categories, id: \.self) { category in
                    Button {
                        viewModel.selectedCategory = category
                    } label: {
                        Text(category)
                            .font(.dm(14, .bold))
                            .foregroundColor(viewModel.selectedCategory == category ? Color.cream : Color.ink)
                            .padding(.horizontal, 20)
                            .frame(height: 44)
                            .background(viewModel.selectedCategory == category ? Color.ink : Color.white)
                            .clipShape(Capsule())
                    }
                }
            }
        }
    }

    var productGrid: some View {
        VStack {
            if viewModel.filteredProducts.isEmpty {
                Text("Nothing matches your search.")
                    .font(.dm(15))
                    .foregroundColor(.mutedText)
                    .padding(.top, 40)
            } else {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(viewModel.filteredProducts) { product in
                        ProductCard(product: product)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}
