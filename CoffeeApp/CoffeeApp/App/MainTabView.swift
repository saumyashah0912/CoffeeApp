import SwiftUI

// The main app after login. It shows one tab at a time and keeps
// the floating tab bar at the bottom.
// Profile is NOT a tab: it opens when you tap the avatar,
// and because it is pushed on top of this screen, the tab bar is hidden there.
struct MainTabView: View {
    @State var selectedTab: AppTab = .home
    @EnvironmentObject var cart: CartViewModel
    @EnvironmentObject var products: ProductStore

    var body: some View {
        NavigationStack {
            Group {
                switch selectedTab {
                case .home:
                    HomeView(selectedTab: $selectedTab)
                case .menu:
                    MenuView()
                case .cart:
                    CartView(selectedTab: $selectedTab)
                }
            }
            .background(Color.appBackground)
            .safeAreaInset(edge: .bottom) {
                // the cart has its own slide-to-pay bar instead of the tab bar
                if selectedTab != .cart {
                    FloatingTabBar(selectedTab: $selectedTab)
                }
            }
        }
        // once the user is logged in: load the menu, their open cart and this order's game play
        .task {
            await products.load()
            await cart.load()
            await cart.loadOrderCount()
            await cart.loadOpenGame()
        }
    }
}
