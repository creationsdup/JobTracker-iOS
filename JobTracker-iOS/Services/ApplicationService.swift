import Foundation

final class ApplicationService {
    static let shared = ApplicationService()

    private init() {}

    func fetchAll() async throws -> [JobApplication] {
        MockJobApplications.all
    }
}
