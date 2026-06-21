import Foundation

final class LibraryService {
    static let shared = LibraryService()

    private init() {}

    func fetchAll() async throws -> [LibraryItem] {
        []
    }
}
