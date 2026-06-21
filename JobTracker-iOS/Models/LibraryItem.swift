import Foundation

enum LibraryItemType: String, Codable, CaseIterable, Identifiable {
    case experience = "Expérience professionnelle"
    case education = "Formation"
    case skill = "Compétence"
    case project = "Projet"
    case certification = "Certification"
    case interest = "Centre d’intérêt"

    var id: String { rawValue }
}

struct LibraryItem: Identifiable, Codable, Hashable {
    let id: UUID
    var type: LibraryItemType
    var title: String
    var subtitle: String?
    var description: String?
    var startDate: Date?
    var endDate: Date?
}
