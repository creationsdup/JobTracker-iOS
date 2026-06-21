import Foundation

final class ATSService {
    static let shared = ATSService()

    private init() {}

    func analyze(cvId: UUID) async throws -> ATSAnalysis {
        throw APIError.notImplemented
    }
}
