import Foundation

final class CVService {
    static let shared = CVService()

    private init() {}

    func fetchAll() async throws -> [CVDocument] {
        []
    }
}
