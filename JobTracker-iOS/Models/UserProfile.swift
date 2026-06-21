import Foundation

struct UserProfile: Identifiable, Codable, Hashable {
    let id: UUID
    var firstName: String
    var lastName: String
    var email: String
    var notificationsEnabled: Bool
}
