import Foundation
import Supabase

extension Error {
    // A readable message to show the customer. Supabase errors carry their own message
    // (for example "Your cart is empty"); anything else uses the normal description.
    var friendlyMessage: String {
        if let postgrestError = self as? PostgrestError {
            return postgrestError.message
        }
        return localizedDescription
    }
}
