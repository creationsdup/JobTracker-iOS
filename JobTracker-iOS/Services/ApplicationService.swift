import Foundation
import Supabase

@MainActor
final class ApplicationService {
    static let shared = ApplicationService()

    private init() {}

    private var table: PostgrestQueryBuilder {
        SupabaseManager.shared.client.from("Application")
    }

    func fetchAll() async throws -> [JobApplication] {
        guard let userId = await SessionManager.shared.userId else { throw ServiceError.notAuthenticated }
        // "userId" is a legacy Prisma `text` column, compared case-sensitively against
        // auth.uid()::text by RLS — Swift's UUID.uuidString is uppercase, so it must be
        // lowercased to match the lowercase values written by the web app.
        // Read is idempotent, so it's safe to retry on a transient network blip.
        return try await RetryPolicy.withNetworkRetry {
            try await table
                .select()
                .eq("userId", value: userId.uuidString.lowercased())
                .order("createdAt", ascending: false)
                .execute()
                .value
        }
    }

    func create(_ application: JobApplication) async throws -> JobApplication {
        try await table
            .insert(application)
            .select()
            .single()
            .execute()
            .value
    }

    // "id" is the same case-sensitive legacy text column as "userId" (see fetchAll) — the
    // filter value must be lowercased or it silently matches zero rows on existing
    // (web-created) applications, since UUID.uuidString is uppercase.
    func update(_ application: JobApplication) async throws -> JobApplication {
        try await table
            .update(application)
            .eq("id", value: application.id.uuidString.lowercased())
            .select()
            .single()
            .execute()
            .value
    }

    func delete(id: UUID) async throws {
        try await table
            .delete()
            .eq("id", value: id.uuidString.lowercased())
            .execute()
    }
}
