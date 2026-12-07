import SwiftUI
import Combine
import Supabase

// The logic behind the login screens.
// Step 1: user types phone number + name -> we ask Supabase to text a code
// Step 2: user types the code -> we verify it and save the user in the "users" table
//
// @MainActor means "do all of this on the main thread", so the screen updates safely.
@MainActor
class LoginViewModel: ObservableObject {
    @Published var phone = ""
    @Published var name = ""
    @Published var code = ""
    @Published var codeSent = false
    @Published var isLoading = false
    @Published var errorMessage = ""

    // Indian numbers: we add +91 in front
    var fullPhone: String {
        return "+91" + phone
    }

    var trimmedName: String {
        return name.trimmingCharacters(in: .whitespaces)
    }

    // keep only digits, up to `limit` of them (called from the screens when the text changes)
    func digitsOnly(_ text: String, limit: Int) -> String {
        return String(text.filter { $0.isNumber }.prefix(limit))
    }

    var canContinue: Bool {
        return phone.count == 10 && trimmedName.count >= 2
    }

    var canVerify: Bool {
        return code.count == 6
    }

    // Step 1: Supabase sends an SMS with a code
    func sendCode() async {
        isLoading = true
        errorMessage = ""
        do {
            try await supabase.auth.signInWithOTP(phone: fullPhone)
            codeSent = true
        } catch {
            errorMessage = "We couldn't send the code. Check your number and try again."
            print("sendCode error: \(error)")
        }
        isLoading = false
    }

    // Step 2: check the code. Returns true if it worked.
    func verifyCode() async -> Bool {
        isLoading = true
        errorMessage = ""
        // 1) check the code. If it is wrong, this throws an error.
        do {
            try await supabase.auth.verifyOTP(phone: fullPhone, token: code, type: .sms)
        } catch {
            errorMessage = "The code is incorrect, please try again."
            print("verifyCode error: \(error)")
            isLoading = false
            return false
        }

        // 2) the user is now logged in. A new number gets a new row in "users"
        //    (an existing number just keeps its row, with the name updated).
        do {
            let session = try await supabase.auth.session
            let newUser = UserProfile(id: session.user.id, name: trimmedName, phone: fullPhone)
            try await supabase.from("users").upsert(newUser).execute()

            isLoading = false
            return true
        } catch {
            errorMessage = "We couldn't save your profile. Please try again."
            print("save user error: \(error)")
            isLoading = false
            return false
        }
    }
}
