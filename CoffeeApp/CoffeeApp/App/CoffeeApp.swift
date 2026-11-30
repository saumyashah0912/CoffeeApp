import SwiftUI

// The app starts here.
// We create two "shared brains" once and give them to every screen:
// - session: knows who is logged in
// - cart: knows what is in the cart
@main
struct CoffeeApp: App {
    @StateObject var session = SessionViewModel()
    @StateObject var cart = CartViewModel()

    init() {
        AppFonts.register()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(session)
                .environmentObject(cart)
        }
    }
}
