import Foundation

/// A preset timeline step the user can add in one tap, mapping to a step status and,
/// optionally, an application-level status the candidacy should advance to.
enum TimelineShortcut: CaseIterable, Identifiable {
    case applicationSent
    case acknowledgement
    case hrInterview
    case managerInterview
    case test
    case offer
    case rejection
    case custom

    var id: Self { self }

    var title: String {
        switch self {
        case .applicationSent: "Candidature envoyée"
        case .acknowledgement: "Accusé de réception"
        case .hrInterview: "Entretien RH"
        case .managerInterview: "Entretien manager"
        case .test: "Test / cas pratique"
        case .offer: "Offre reçue"
        case .rejection: "Refus"
        case .custom: "Étape libre"
        }
    }

    var subtitle: String {
        switch self {
        case .applicationSent: "Statut: Postulée"
        case .acknowledgement: "Statut: Pré-sélection"
        case .hrInterview: "Statut: Entretien"
        case .managerInterview: "Statut: Entretien"
        case .test: "Statut: Test technique"
        case .offer: "Statut: Offre reçue"
        case .rejection: "Statut: Refusée"
        case .custom: "Personnaliser cette étape"
        }
    }

    var emoji: String {
        switch self {
        case .applicationSent: "📤"
        case .acknowledgement: "📩"
        case .hrInterview: "🎙️"
        case .managerInterview: "🧑‍💼"
        case .test: "📋"
        case .offer: "✅"
        case .rejection: "❌"
        case .custom: "✏️"
        }
    }

    var stepStatus: StepStatus {
        switch self {
        case .applicationSent, .acknowledgement, .offer:
            .completed
        case .hrInterview, .managerInterview, .test, .custom:
            .inProgress
        case .rejection:
            .cancelled
        }
    }

    /// The application-level status this shortcut should advance to, if any.
    /// `.acknowledgement` and `.custom` don't map to a distinct `ApplicationStatus`, so they leave it unchanged.
    var applicationStatus: ApplicationStatus? {
        switch self {
        case .applicationSent: .applied
        case .hrInterview, .managerInterview, .test: .interview
        case .offer: .offer
        case .rejection: .rejected
        case .acknowledgement, .custom: nil
        }
    }
}
