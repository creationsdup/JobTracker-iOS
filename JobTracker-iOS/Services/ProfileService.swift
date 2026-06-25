import Foundation
import Supabase

@MainActor
final class ProfileService {
    static let shared = ProfileService()

    private init() {}

    private var table: PostgrestQueryBuilder {
        SupabaseManager.shared.client.from("Profile")
    }

    func fetchCurrent() async throws -> UserProfile {
        guard let userId = await SessionManager.shared.userId else { throw ServiceError.notAuthenticated }
        return try await RetryPolicy.withNetworkRetry {
            try await table
                .select()
                .eq("id", value: userId)
                .single()
                .execute()
                .value
        }
    }

    func update(_ profile: UserProfile) async throws -> UserProfile {
        try await table
            .update(profile)
            .eq("id", value: profile.id)
            .select()
            .single()
            .execute()
            .value
    }
}
