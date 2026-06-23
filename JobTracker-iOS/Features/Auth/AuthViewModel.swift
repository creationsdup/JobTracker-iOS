import Foundation

@Observable
@MainActor
final class AuthViewModel {
    var email = ""
    var password = ""
    var firstName = ""
    var lastName = ""
    var birthDate: Date?

    var isLoading = false
    var errorMessage: String?
    var needsEmailConfirmation = false

    var canSubmitLogin: Bool {
        !email.isEmpty && !password.isEmpty
    }

    var canSubmitSignUp: Bool {
        canSubmitLogin && !firstName.isEmpty && !lastName.isEmpty
    }

    func signIn() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            try await AuthManager.shared.signIn(email: email, password: password)
        } catch {
            errorMessage = UserFacingError.message(for: error)
        }
    }

    func signUp() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            needsEmailConfirmation = try await AuthManager.shared.signUp(
                email: email,
                password: password,
                firstName: firstName,
                lastName: lastName,
                birthDate: birthDate
            )
        } catch {
            errorMessage = UserFacingError.message(for: error)
        }
    }

    func sendPasswordReset() async -> Bool {
        guard !email.isEmpty else {
            errorMessage = "Saisissez votre email pour recevoir le lien de réinitialisation."
            return false
        }
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            try await AuthManager.shared.sendPasswordReset(email: email)
            return true
        } catch {
            errorMessage = UserFacingError.message(for: error)
            return false
        }
    }
}
