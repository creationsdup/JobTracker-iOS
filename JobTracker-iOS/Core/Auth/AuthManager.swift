import Foundation
import Supabase

final class AuthManager {
    static let shared = AuthManager()

    private init() {}

    private var auth: AuthClient { SupabaseManager.shared.client.auth }

    func signIn(email: String, password: String) async throws {
        try await auth.signIn(email: email, password: password)
    }

    /// Returns `true` when Supabase requires email confirmation before a session is granted.
    @discardableResult
    func signUp(
        email: String,
        password: String,
        firstName: String,
        lastName: String,
        birthDate: Date?
    ) async throws -> Bool {
        var metadata: [String: AnyJSON] = [
            "firstName": .string(firstName),
            "lastName": .string(lastName),
        ]
        if let birthDate {
            metadata["birthDate"] = .string(ISO8601DateFormatter().string(from: birthDate))
        }

        let response = try await auth.signUp(email: email, password: password, data: metadata)
        return response.session == nil
    }

    func signOut() async throws {
        try await auth.signOut()
    }

    func sendPasswordReset(email: String) async throws {
        try await auth.resetPasswordForEmail(email)
    }
}
