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

    init(
        id: UUID = UUID(),
        applicationId: UUID,
        title: String,
        date: Date,
        time: String? = nil,
        notes: String? = nil,
        status: StepStatus,
        order: Int,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.applicationId = applicationId
        self.title = title
        self.date = date
        self.time = time
        self.notes = notes
        self.status = status
        self.order = order
        self.createdAt = createdAt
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

    // "id" and "applicationId" are legacy Prisma `text` columns compared case-sensitively
    // (the RLS policy joins against "Application"."id", itself a `text` column) — UUID's
    // synthesized encoding is uppercase, which fails that comparison, so both are written
    // out lowercase explicitly. See JobApplication.userId for the same pattern.
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id.uuidString.lowercased(), forKey: .id)
        try container.encode(applicationId.uuidString.lowercased(), forKey: .applicationId)
        try container.encode(title, forKey: .title)
        try container.encode(Self.dateOnlyFormatter.string(from: date), forKey: .date)
        try container.encodeIfPresent(time, forKey: .time)
        try container.encodeIfPresent(notes, forKey: .notes)
        try container.encode(status, forKey: .status)
        try container.encode(order, forKey: .order)
        try container.encode(createdAt, forKey: .createdAt)
    }
}
