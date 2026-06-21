import Foundation

struct CVDocument: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var templateName: String
    var fileURL: URL?
    var createdAt: Date
    var updatedAt: Date
}
