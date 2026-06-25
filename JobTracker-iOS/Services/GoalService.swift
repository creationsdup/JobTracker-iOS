import Foundation
import Supabase

@MainActor
final class GoalService {
    static let shared = GoalService()

    private init() {}

    private var table: PostgrestQueryBuilder {
        SupabaseManager.shared.client.from("user_goals")
    }

    func fetchAll() async throws -> [Goal] {
        guard let userId = await SessionManager.shared.userId else { throw ServiceError.notAuthenticated }
        return try await table
            .select()
            .eq("user_id", value: userId)
            .order("created_at", ascending: true)
            .execute()
            .value
    }
}
