import Foundation

struct Goal: Identifiable, Codable, Hashable {
    let id: UUID
    var monthlyApplicationsTarget: Int
    var monthlyInterviewsTarget: Int
    var monthlyFollowUpsTarget: Int
    var currentApplications: Int
    var currentInterviews: Int
    var currentFollowUps: Int
    var periodStart: Date
}
