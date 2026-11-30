import SwiftUI
import Combine
import Supabase

// Remembers who is logged in. Every screen can read it
// (it was given to the app in CoffeeApp.swift).
@MainActor
class SessionViewModel: ObservableObject {
    @Published var isChecking = true          // true while we look for a saved login
    @Published var isLoggedIn = false
    @Published var currentUser: UserProfile?

    // Runs when the app opens and right after login.
    // Supabase keeps the login saved on the phone, so users don't log in every time.
    func checkSession() async {
        do {
            let session = try await supabase.auth.session

            let user: UserProfile = try await supabase
                .from("users")
                .select()
                .eq("id", value: session.user.id.uuidString)
                .single()
                .execute()
                .value

            currentUser = user
            isLoggedIn = true
        } catch {
            // no saved login (or no row in "users" yet)
            isLoggedIn = false
        }
        isChecking = false
    }

    func logout() async {
        try? await supabase.auth.signOut()
        currentUser = nil
        isLoggedIn = false
    }
}
