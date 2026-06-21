import Foundation

enum MockUserProfile {
    static let maël = UserProfile(
        id: UUID(),
        firstName: "Maël",
        lastName: "Dupin",
        email: "dupin.mael@gmail.com",
        notificationsEnabled: true
    )
}
