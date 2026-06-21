import Foundation

final class SecureStorage {
    static let shared = SecureStorage()

    private init() {}

    func save(_ value: String, for key: String) {
        // Phase 4: persist via Keychain, never UserDefaults for secrets.
    }

    func read(for key: String) -> String? {
        nil
    }
}
