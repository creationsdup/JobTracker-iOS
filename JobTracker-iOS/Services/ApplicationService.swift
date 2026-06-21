import Foundation
import Supabase

final class ApplicationService {
    static let shared = ApplicationService()

    private init() {}

    private var table: PostgrestQueryBuilder {
        SupabaseManager.shared.client.from("Application")
    }

    func fetchAll() async throws -> [JobApplication] {
        guard let userId = SessionManager.shared.userId else { throw ServiceError.notAuthenticated }
        // "userId" is a legacy Prisma `text` column, compared case-sensitively against
        // auth.uid()::text by RLS — Swift's UUID.uuidString is uppercase, so it must be
        // lowercased to match the lowercase values written by the web app.
        return try await table
            .select()
            .eq("userId", value: userId.uuidString.lowercased())
            .order("createdAt", ascending: false)
            .execute()
            .value
    }
}
