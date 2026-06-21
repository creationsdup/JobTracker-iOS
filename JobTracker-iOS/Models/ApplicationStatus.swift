import Foundation

enum ApplicationStatus: String, Codable, CaseIterable, Identifiable {
    case toApply = "À postuler"
    case applied = "Postulée"
    case interview = "Entretien"
    case offer = "Offre"
    case rejected = "Refusée"
    case archived = "Archivée"

    var id: String { rawValue }
}
