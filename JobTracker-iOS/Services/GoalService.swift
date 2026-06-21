import Foundation

final class GoalService {
    static let shared = GoalService()

    private init() {}

    func fetchCurrentMonth() async throws -> [Goal] {
        MockGoals.currentMonth
    }
}
