import Foundation
import Supabase

final class TimelineService {
    static let shared = TimelineService()

    private init() {}

    private var table: PostgrestQueryBuilder {
        SupabaseManager.shared.client.from("TimelineStep")
    }

    func fetchSteps(applicationId: UUID) async throws -> [TimelineStep] {
        try await table
            .select()
            .eq("applicationId", value: applicationId.uuidString)
            .order("date", ascending: true)
            .order("order", ascending: true)
            .execute()
            .value
    }
}
