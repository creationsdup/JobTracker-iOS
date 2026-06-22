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

    // "userId" is a legacy Prisma `text` column compared case-sensitively against
    // auth.uid()::text by RLS — UUID's synthesized encoding is uppercase, which would
    // make inserts/updates fail the RLS check, so it's written out lowercase explicitly.
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(userId.uuidString.lowercased(), forKey: .userId)
        try container.encode(companyName, forKey: .companyName)
        try container.encode(jobTitle, forKey: .jobTitle)
        try container.encode(status, forKey: .status)
        try container.encode(priority, forKey: .priority)
        try container.encodeIfPresent(location, forKey: .location)
        try container.encodeIfPresent(contractType, forKey: .contractType)
        try container.encodeIfPresent(salary, forKey: .salary)
        try container.encodeIfPresent(offerURL, forKey: .offerURL)
        try container.encodeIfPresent(appliedAt, forKey: .appliedAt)
        try container.encodeIfPresent(nextFollowUpAt, forKey: .nextFollowUpAt)
        try container.encodeIfPresent(notes, forKey: .notes)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
    }
}
