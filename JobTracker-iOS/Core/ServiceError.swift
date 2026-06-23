import Foundation

enum ServiceError: Error {
    case notImplemented
    case notAuthenticated
}

enum UserFacingError {
    static func message(for error: Error) -> String {
        if let serviceError = error as? ServiceError {
            switch serviceError {
            case .notAuthenticated:
                return "Votre session a expiré. Reconnectez-vous pour continuer."
            case .notImplemented:
                return "Cette fonctionnalité n'est pas encore disponible sur iPhone."
            }
        }

        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain {
            return "Connexion impossible. Vérifiez votre réseau puis réessayez."
        }

        return "Une erreur est survenue. Réessayez dans quelques instants."
    }
}
