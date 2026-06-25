import Foundation
import Supabase

@MainActor
final class TimelineService {
    static let shared = TimelineService()

    private init() {}

    private var table: PostgrestQueryBuilder {
        SupabaseManager.shared.client.from("TimelineStep")
    }

    // "applicationId"/"id" are legacy Prisma `text` columns compared case-sensitively —
    // see TimelineStep's encode(to:) for the same gotcha on the write side.
    func fetchSteps(applicationId: UUID) async throws -> [TimelineStep] {
        try await RetryPolicy.withNetworkRetry {
            try await table
                .select()
                .eq("applicationId", value: applicationId.uuidString.lowercased())
                .order("date", ascending: true)
                .order("order", ascending: true)
                .execute()
                .value
        }
    }

    func create(_ step: TimelineStep) async throws -> TimelineStep {
        try await table
            .insert(step)
            .select()
            .single()
            .execute()
            .value
    }

    func update(_ step: TimelineStep) async throws -> TimelineStep {
        try await table
            .update(step)
            .eq("id", value: step.id.uuidString.lowercased())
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
