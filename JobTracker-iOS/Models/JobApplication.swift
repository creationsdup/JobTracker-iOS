import Foundation

struct JobApplication: Identifiable, Codable, Hashable {
    let id: UUID
    var userId: UUID
    var companyName: String
    var jobTitle: String
    var status: ApplicationStatus
    var priority: ApplicationPriority
    var location: String?
    var contractType: String?
    var salary: String?
    var offerURL: String?
    var appliedAt: Date?
    var nextFollowUpAt: Date?
    var notes: String?
    var createdAt: Date
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId
        case companyName = "company"
        case jobTitle = "position"
        case status
        case priority
        case location
        case contractType
        case salary
        case offerURL = "jobUrl"
        case appliedAt
        case nextFollowUpAt
        case notes
        case createdAt
        case updatedAt
    }
}
