import SwiftUI

// The three tabs. Profile is not here on purpose.
enum AppTab {
    case home
    case menu
    case cart
}

// The black pill at the bottom (68 tall). The selected tab gets a green pill with its name.
struct FloatingTabBar: View {
    @Binding var selectedTab: AppTab
    @EnvironmentObject var cart: CartViewModel

    var body: some View {
        HStack {
            tabButton(tab: .home, icon: "house", title: "home", badge: 0)
            Spacer()
            tabButton(tab: .menu, icon: "cup.and.saucer", title: "menu", badge: 0)
            Spacer()
            tabButton(tab: .cart, icon: "bag", title: "cart", badge: cart.itemCount)
        }
        .padding(8)
        .frame(height: 68)
        .background(Color.ink)
        .clipShape(Capsule())
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    func tabButton(tab: AppTab, icon: String, title: String, badge: Int) -> some View {
        let isSelected = selectedTab == tab

        return Button {
            selectedTab = tab
        } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                if isSelected {
                    Text(title)
                        .font(.dm(14, .bold))
                }
            }
            .foregroundColor(isSelected ? Color.ink : Color.cream)
            .padding(.horizontal, isSelected ? 22 : 0)
            .frame(minWidth: 52, minHeight: 52)
            .background(isSelected ? Color.lime : Color.clear)
            .clipShape(Capsule())
            .overlay(alignment: .topTrailing) {
                // small red number on the cart tab
                if badge > 0 && !isSelected {
                    Text("\(badge)")
                        .font(.dm(11, .bold))
                        .foregroundColor(.white)
                        .frame(minWidth: 18, minHeight: 18)
                        .background(Color.tomato)
                        .clipShape(Circle())
                        .offset(x: -2, y: 4)
                }
            }
        }
    }
}
