import Foundation

/// Mirrors the "Experience" table's `type` enum. CLAUDE.md's Compétence/
/// Certification/Centre d'intérêt categories aren't separate library rows in
/// the real backend — those live as plain string tags on Profile.skills /
/// Profile.interests instead.
enum LibraryItemType: String, CaseIterable, Identifiable, Codable, Hashable {
    case work = "WORK"
    case volunteer = "VOLUNTEER"
    case education = "EDUCATION"
    case project = "PROJECT"
    case other = "OTHER"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .work: "Expérience professionnelle"
        case .volunteer: "Bénévolat"
        case .education: "Formation"
        case .project: "Projet"
        case .other: "Autre"
        }
    }
}

struct LibraryItem: Identifiable, Codable, Hashable {
    let id: UUID
    var userId: UUID
    var type: LibraryItemType
    var title: String
    var organization: String
    var location: String?
    var startDate: Date
    var endDate: Date?
    var current: Bool
    var description: String?
    var skills: [String]
    var subsection: String?
    var sourceCvId: UUID?
    var createdAt: Date
}
