import Foundation
import Supabase

@MainActor
final class LibraryService {
    static let shared = LibraryService()

    private init() {}

    private var table: PostgrestQueryBuilder {
        SupabaseManager.shared.client.from("Experience")
    }

    func fetchAll() async throws -> [LibraryItem] {
        guard let userId = await SessionManager.shared.userId else { throw ServiceError.notAuthenticated }
        // "userId" is a legacy Prisma `text` column — see ApplicationService.fetchAll().
        return try await table
            .select()
            .eq("userId", value: userId.uuidString.lowercased())
            .order("startDate", ascending: false)
            .execute()
            .value
    }
}
