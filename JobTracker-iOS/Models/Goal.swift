import Foundation

/// Mirrors `user_goals`: a job-search target (criteria + personal application
/// target) used for scoring/matching, not a monthly counter — progress against
/// `personalTarget` is computed from `JobApplication` data, not stored here.
struct Goal: Identifiable, Hashable {
    let id: UUID
    var userId: UUID
    var targetTitle: String?
    var targetRoles: [String]
    var contractTypes: [String]
    var locations: [String]
    var targetCompanies: [String]
    var sectors: [String]
    var keywordsWanted: [String]
    var keywordsExcluded: [String]
    var experienceLevel: [String]
    var scoringPriorities: String?
    var targetDate: Date?
    var personalTarget: Int?
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case targetTitle = "target_title"
        case targetRoles = "target_roles"
        case contractTypes = "contract_types"
        case locations
        case targetCompanies = "target_companies"
        case sectors
        case keywordsWanted = "keywords_wanted"
        case keywordsExcluded = "keywords_excluded"
        case experienceLevel = "experience_level"
        case scoringPriorities = "scoring_priorities"
        case targetDate = "target_date"
        case personalTarget = "personal_target"
        case isActive = "is_active"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    /// "target_date" is a Postgres `date` column (no time component), unlike every other
    /// timestamp in this app, so it needs its own formatter instead of the default ISO8601
    /// datetime decoding used for createdAt/updatedAt.
    private static let targetDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter
    }()
}

extension Goal: Codable {
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        userId = try container.decode(UUID.self, forKey: .userId)
        targetTitle = try container.decodeIfPresent(String.self, forKey: .targetTitle)
        targetRoles = try container.decode([String].self, forKey: .targetRoles)
        contractTypes = try container.decode([String].self, forKey: .contractTypes)
        locations = try container.decode([String].self, forKey: .locations)
        targetCompanies = try container.decode([String].self, forKey: .targetCompanies)
        sectors = try container.decode([String].self, forKey: .sectors)
        keywordsWanted = try container.decode([String].self, forKey: .keywordsWanted)
        keywordsExcluded = try container.decode([String].self, forKey: .keywordsExcluded)
        experienceLevel = try container.decode([String].self, forKey: .experienceLevel)
        scoringPriorities = try container.decodeIfPresent(String.self, forKey: .scoringPriorities)
        if let dateString = try container.decodeIfPresent(String.self, forKey: .targetDate) {
            targetDate = Self.targetDateFormatter.date(from: dateString)
        } else {
            targetDate = nil
        }
        personalTarget = try container.decodeIfPresent(Int.self, forKey: .personalTarget)
        isActive = try container.decode(Bool.self, forKey: .isActive)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(userId, forKey: .userId)
        try container.encodeIfPresent(targetTitle, forKey: .targetTitle)
        try container.encode(targetRoles, forKey: .targetRoles)
        try container.encode(contractTypes, forKey: .contractTypes)
        try container.encode(locations, forKey: .locations)
        try container.encode(targetCompanies, forKey: .targetCompanies)
        try container.encode(sectors, forKey: .sectors)
        try container.encode(keywordsWanted, forKey: .keywordsWanted)
        try container.encode(keywordsExcluded, forKey: .keywordsExcluded)
        try container.encode(experienceLevel, forKey: .experienceLevel)
        try container.encodeIfPresent(scoringPriorities, forKey: .scoringPriorities)
        if let targetDate {
            try container.encode(Self.targetDateFormatter.string(from: targetDate), forKey: .targetDate)
        } else {
            try container.encodeNil(forKey: .targetDate)
        }
        try container.encodeIfPresent(personalTarget, forKey: .personalTarget)
        try container.encode(isActive, forKey: .isActive)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
    }
}
