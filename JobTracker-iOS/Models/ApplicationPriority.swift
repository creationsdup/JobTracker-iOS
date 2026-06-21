import Foundation

enum ApplicationPriority: String, Codable, CaseIterable, Identifiable, Hashable {
    case low = "LOW"
    case medium = "MEDIUM"
    case high = "HIGH"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .low: "Faible"
        case .medium: "Moyenne"
        case .high: "Haute"
        }
    }
}
