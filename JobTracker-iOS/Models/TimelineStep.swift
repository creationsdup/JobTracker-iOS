import Foundation

enum StepStatus: String, Codable, CaseIterable, Hashable {
    case upcoming = "UPCOMING"
    case inProgress = "IN_PROGRESS"
    case completed = "COMPLETED"
    case cancelled = "CANCELLED"
}

struct TimelineStep: Identifiable, Codable, Hashable {
    let id: UUID
    var applicationId: UUID
    var title: String
    var date: Date
    var time: String?
    var notes: String?
    var status: StepStatus
    var order: Int
    var createdAt: Date

    /// "date" is a Postgres `date` column (no time component) — see UserProfile.birthDate.
    private static let dateOnlyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter
    }()

    enum CodingKeys: String, CodingKey {
        case id, applicationId, title, date, time, notes, status, order, createdAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        applicationId = try container.decode(UUID.self, forKey: .applicationId)
        title = try container.decode(String.self, forKey: .title)
        let dateString = try container.decode(String.self, forKey: .date)
        date = Self.dateOnlyFormatter.date(from: dateString) ?? Date()
        time = try container.decodeIfPresent(String.self, forKey: .time)
        notes = try container.decodeIfPresent(String.self, forKey: .notes)
        status = try container.decode(StepStatus.self, forKey: .status)
        order = try container.decode(Int.self, forKey: .order)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(applicationId, forKey: .applicationId)
        try container.encode(title, forKey: .title)
        try container.encode(Self.dateOnlyFormatter.string(from: date), forKey: .date)
        try container.encodeIfPresent(time, forKey: .time)
        try container.encodeIfPresent(notes, forKey: .notes)
        try container.encode(status, forKey: .status)
        try container.encode(order, forKey: .order)
        try container.encode(createdAt, forKey: .createdAt)
    }
}
