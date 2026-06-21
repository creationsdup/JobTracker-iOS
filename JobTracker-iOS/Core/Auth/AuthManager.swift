import Foundation

final class AuthManager {
    static let shared = AuthManager()

    private init() {}

    func login(email: String, password: String) async throws {
        throw APIError.notImplemented
    }

    func logout() {
        // Phase 4: clear session via SessionManager + SecureStorage.
    }
}
