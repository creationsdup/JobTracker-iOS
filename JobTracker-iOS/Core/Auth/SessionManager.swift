import Foundation

final class SessionManager {
    static let shared = SessionManager()

    private(set) var isAuthenticated = false

    private init() {}
}
