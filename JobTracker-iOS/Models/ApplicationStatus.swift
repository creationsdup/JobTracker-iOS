import Foundation

enum ApplicationStatus: CaseIterable, Identifiable, Hashable {
    case toApply
    case applied
    case interview
    case offer
    case rejected

    var id: String { dbValue }

    var displayName: String {
        switch self {
        case .toApply: "À postuler"
        case .applied: "Postulée"
        case .interview: "Entretien"
        case .offer: "Offre"
        case .rejected: "Refusée"
        }
    }

    /// The exact value accepted by the Postgres "ApplicationStatus" enum.
    /// The enum only has 5 labels (SAVED/APPLIED/INTERVIEW/OFFER/REJECTED) — "WISHLIST"
    /// is the web app's UI-facing label for .toApply, normalized to "SAVED" before it writes
    /// to this column (see the web repo's lib/applicationStatus.ts).
    var dbValue: String {
        switch self {
        case .toApply: "SAVED"
        case .applied: "APPLIED"
        case .interview: "INTERVIEW"
        case .offer: "OFFER"
        case .rejected: "REJECTED"
        }
    }
}

extension ApplicationStatus: Codable {
    init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        switch raw.uppercased() {
        case "WISHLIST", "SAVED": self = .toApply
        case "APPLIED": self = .applied
        case "PHONE_SCREEN", "INTERVIEW", "TECHNICAL_TEST": self = .interview
        case "OFFER", "ACCEPTED": self = .offer
        case "REJECTED", "WITHDRAWN": self = .rejected
        default: self = .toApply
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(dbValue)
    }
}
