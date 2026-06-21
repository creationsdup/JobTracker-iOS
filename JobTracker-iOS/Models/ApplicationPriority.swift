import Foundation

enum ApplicationPriority: String, Codable, CaseIterable, Identifiable {
    case low = "Faible"
    case medium = "Moyenne"
    case high = "Haute"

    var id: String { rawValue }
}
