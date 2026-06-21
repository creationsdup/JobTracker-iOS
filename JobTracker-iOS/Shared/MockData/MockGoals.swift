import Foundation

enum MockGoals {
    static let currentMonth: [Goal] = [
        Goal(
            id: UUID(),
            monthlyApplicationsTarget: 20,
            monthlyInterviewsTarget: 5,
            monthlyFollowUpsTarget: 10,
            currentApplications: 8,
            currentInterviews: 2,
            currentFollowUps: 4,
            periodStart: Date()
        )
    ]
}
