import Foundation

struct ATSAnalysis: Identifiable, Codable, Hashable {
    let id: UUID
    var cvId: UUID
    var applicationId: UUID?
    var globalScore: Int
    var detectedKeywords: [String]
    var missingKeywords: [String]
    var strengths: [String]
    var suggestions: [String]
    var createdAt: Date
}
