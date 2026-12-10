import SwiftUI
import Supabase

// Opened from the user card on the Profile screen.
// The customer can change their name. The phone number is what they log in with, so it is only shown.
struct PersonalInfoView: View {
    @EnvironmentObject var session: SessionViewModel
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var isSaving = false
    @State private var errorMessage = ""
    @State private var didSave = false

    var trimmedName: String {
        return name.trimmingCharacters(in: .whitespaces)
    }

    // Save only when there is a name and it is different from the saved one
    var canSave: Bool {
        return trimmedName != "" && trimmedName != session.currentUser?.name
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Personal info")
                    .font(.dm(28, .heavy))
                    .foregroundColor(.ink)
                    .padding(.top, 4)

                avatar
                    .padding(.top, 24)

                InputField(label: "Name", placeholder: "Your name", text: $name)
                    .padding(.top, 28)

                VStack(alignment: .leading, spacing: 8) {
                    InputField(label: "Mobile number", placeholder: "", text: .constant(formattedPhone))
                        .disabled(true)
                    Text("Your number is used to log in, so it can't be changed.")
                        .font(.dm(12))
                        .foregroundColor(.mutedText)
                        .padding(.leading, 6)
                }
                .padding(.top, 18)

                if errorMessage != "" {
                    Text(errorMessage)
                        .font(.dm(13))
                        .foregroundColor(.red)
                        .padding(.top, 14)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color.appBackground)
        // the save button stays at the bottom of the screen
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: didSave ? "Saved" : "Save changes",
                          isEnabled: canSave,
                          isLoading: isSaving) {
                Task {
                    await save()
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 10)
            .padding(.bottom, 8)
            .background(Color.appBackground)
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("")
        .tint(Color.ink)
        .onAppear {
            name = session.currentUser?.name ?? ""
        }
    }

    // MARK: - Pieces of the screen

    // the round avatar with the first letters of the name (same look as on the Profile screen)
    var avatar: some View {
        Text(initials)
            .font(.dm(34, .bold))
            .foregroundColor(.ink)
            .frame(width: 96, height: 96)
            .background(Color.tileLilac)
            .clipShape(Circle())
            .frame(maxWidth: .infinity)
    }

    // follows the name while typing, "Sam Shah" -> "SS"
    var initials: String {
        let letters = trimmedName.split(separator: " ").prefix(2).compactMap { $0.first }
        return String(letters).uppercased()
    }

    // "+919876543210" -> "+91 98765 43210"
    var formattedPhone: String {
        let phone = session.currentUser?.phone ?? ""
        guard phone.hasPrefix("+91"), phone.count == 13 else { return phone }
        let digits = phone.dropFirst(3)
        return "+91 \(digits.prefix(5)) \(digits.suffix(5))"
    }

    // MARK: - Actions

    func save() async {
        guard let user = session.currentUser else { return }
        isSaving = true
        errorMessage = ""
        didSave = false
        defer { isSaving = false }

        do {
            try await supabase
                .from("users")
                .update(["name": trimmedName])
                .eq("id", value: user.id.uuidString)
                .execute()

            var updated = user
            updated.name = trimmedName
            session.currentUser = updated       // the Profile and Home screens pick up the new name
            name = trimmedName
            didSave = true
        } catch {
            errorMessage = error.friendlyMessage
            print("save name error: \(error)")
        }
    }
}
