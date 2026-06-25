import Foundation
import Supabase

@MainActor
final class CVService {
    static let shared = CVService()

    private init() {}

    private var table: PostgrestQueryBuilder {
        SupabaseManager.shared.client.from("cv_documents")
    }

    func fetchAll() async throws -> [CVDocument] {
        guard let userId = await SessionManager.shared.userId else { throw ServiceError.notAuthenticated }
        return try await table
            .select()
            .eq("user_id", value: userId)
            .order("created_at", ascending: false)
            .execute()
            .value
    }
}
