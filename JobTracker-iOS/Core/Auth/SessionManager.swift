import Foundation
import Supabase

@Observable
@MainActor
final class SessionManager {
    static let shared = SessionManager()

    private(set) var userId: UUID?
    private(set) var isAuthenticated = false
    private(set) var isLoading = true

    private init() {
        Task { await observeAuthChanges() }
    }

    private func observeAuthChanges() async {
        for await (_, session) in SupabaseManager.shared.client.auth.authStateChanges {
            userId = session?.user.id
            isAuthenticated = session != nil && session?.isExpired == false
            isLoading = false
        }
    }
}
