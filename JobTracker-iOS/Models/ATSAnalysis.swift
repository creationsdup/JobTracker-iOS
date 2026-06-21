import Foundation

struct ATSAnalysis: Identifiable, Codable, Hashable {
    let id: UUID
    var userId: UUID
    var cvId: UUID
    var applicationId: UUID?
    var title: String
    var jobDescription: String?
    var score: Int
    var missingKeywords: [String]
    var recommendations: String?
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case cvId = "cv_id"
        case applicationId = "application_id"
        case title
        case jobDescription = "job_description"
        case score
        case missingKeywords = "missing_keywords"
        case recommendations
        case createdAt = "created_at"
    }
}
