import Foundation

@Observable
@MainActor
final class GoalsViewModel {
    enum LoadState: Equatable {
        case loading
        case loaded
        case error(String)
    }

    private(set) var goals: [Goal] = []
    private(set) var state: LoadState = .loading
    private var hasLoaded = false

    var activeGoal: Goal? {
        goals.first(where: \.isActive)
    }

    func load(force: Bool = false) async {
        guard force || !hasLoaded else { return }
        if !hasLoaded {
            state = .loading
        }
        do {
            goals = try await GoalService.shared.fetchAll()
            state = .loaded
            hasLoaded = true
        } catch {
            state = .error(UserFacingError.message(for: error))
        }
    }
}
