import Foundation

enum CVStatus: String, CaseIterable, Identifiable, Codable, Hashable {
    case active
    case toReview = "to_review"
    case archived

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .active: "Actif"
        case .toReview: "À vérifier"
        case .archived: "Archivé"
        }
    }
}

enum CVFileType: String, Codable, Hashable {
    case pdf
    case docx
}

struct CVDocument: Identifiable, Codable, Hashable {
    let id: UUID
    var userId: UUID
    var fileName: String
    var filePath: String
    var fileType: CVFileType
    var fileSize: Int
    var status: CVStatus
    var atsScore: Int?
    var createdAt: Date
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case fileName = "file_name"
        case filePath = "file_path"
        case fileType = "file_type"
        case fileSize = "file_size"
        case status
        case atsScore = "ats_score"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
