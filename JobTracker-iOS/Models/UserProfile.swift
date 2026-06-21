import Foundation

struct UserProfile: Identifiable, Hashable {
    let id: UUID
    var fullName: String
    var email: String
    var phone: String?
    var location: String?
    var title: String?
    var summary: String?
    var website: String?
    var linkedin: String?
    var github: String?
    var avatarUrl: String?
    var skills: [String]
    var interests: [String]
    var language: String
    var remindersEnabled: Bool
    var reminderThresholdDays: Int
    var birthDate: Date?
    var createdAt: Date

    /// "birthDate" is a Postgres `date` column (no time component), unlike createdAt, so it
    /// needs its own formatter instead of the default ISO8601 datetime decoding.
    private static let birthDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter
    }()
}

extension UserProfile: Codable {
    enum CodingKeys: String, CodingKey {
        case id, fullName, email, phone, location, title, summary, website, linkedin, github
        case avatarUrl, skills, interests, language, remindersEnabled, reminderThresholdDays
        case birthDate, createdAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        fullName = try container.decode(String.self, forKey: .fullName)
        email = try container.decode(String.self, forKey: .email)
        phone = try container.decodeIfPresent(String.self, forKey: .phone)
        location = try container.decodeIfPresent(String.self, forKey: .location)
        title = try container.decodeIfPresent(String.self, forKey: .title)
        summary = try container.decodeIfPresent(String.self, forKey: .summary)
        website = try container.decodeIfPresent(String.self, forKey: .website)
        linkedin = try container.decodeIfPresent(String.self, forKey: .linkedin)
        github = try container.decodeIfPresent(String.self, forKey: .github)
        avatarUrl = try container.decodeIfPresent(String.self, forKey: .avatarUrl)
        skills = try container.decode([String].self, forKey: .skills)
        interests = try container.decode([String].self, forKey: .interests)
        language = try container.decode(String.self, forKey: .language)
        remindersEnabled = try container.decode(Bool.self, forKey: .remindersEnabled)
        reminderThresholdDays = try container.decode(Int.self, forKey: .reminderThresholdDays)
        if let dateString = try container.decodeIfPresent(String.self, forKey: .birthDate) {
            birthDate = Self.birthDateFormatter.date(from: dateString)
        } else {
            birthDate = nil
        }
        createdAt = try container.decode(Date.self, forKey: .createdAt)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(fullName, forKey: .fullName)
        try container.encode(email, forKey: .email)
        try container.encodeIfPresent(phone, forKey: .phone)
        try container.encodeIfPresent(location, forKey: .location)
        try container.encodeIfPresent(title, forKey: .title)
        try container.encodeIfPresent(summary, forKey: .summary)
        try container.encodeIfPresent(website, forKey: .website)
        try container.encodeIfPresent(linkedin, forKey: .linkedin)
        try container.encodeIfPresent(github, forKey: .github)
        try container.encodeIfPresent(avatarUrl, forKey: .avatarUrl)
        try container.encode(skills, forKey: .skills)
        try container.encode(interests, forKey: .interests)
        try container.encode(language, forKey: .language)
        try container.encode(remindersEnabled, forKey: .remindersEnabled)
        try container.encode(reminderThresholdDays, forKey: .reminderThresholdDays)
        if let birthDate {
            try container.encode(Self.birthDateFormatter.string(from: birthDate), forKey: .birthDate)
        } else {
            try container.encodeNil(forKey: .birthDate)
        }
        try container.encode(createdAt, forKey: .createdAt)
    }
}
