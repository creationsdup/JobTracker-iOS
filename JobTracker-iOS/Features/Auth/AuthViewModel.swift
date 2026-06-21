import Foundation

@Observable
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
            errorMessage = error.localizedDescription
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
            errorMessage = error.localizedDescription
        }
    }

    func sendPasswordReset() async {
        guard !email.isEmpty else { return }
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            try await AuthManager.shared.sendPasswordReset(email: email)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
