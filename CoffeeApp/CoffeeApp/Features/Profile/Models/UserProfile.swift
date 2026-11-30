import Foundation

// One row of the "users" table in Supabase.
// (We call it UserProfile because Supabase already has its own type named "User".)
struct UserProfile: Codable, Identifiable {
    var id: UUID
    var name: String
    var phone: String

    // first letters of the name, for the round avatar. "Sam Shah" -> "SS"
    var initials: String {
        let letters = name.split(separator: " ").prefix(2).compactMap { $0.first }
        return String(letters).uppercased()
    }
}
