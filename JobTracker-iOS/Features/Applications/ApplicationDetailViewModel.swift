import Foundation

@Observable
@MainActor
final class ApplicationDetailViewModel {
    enum LoadState: Equatable {
        case loading
        case loaded
        case error(String)
    }

    private(set) var steps: [TimelineStep] = []
    private(set) var state: LoadState = .loading

    func load(applicationId: UUID) async {
        state = .loading
        do {
            steps = try await TimelineService.shared.fetchSteps(applicationId: applicationId)
            state = .loaded
        } catch {
            state = .error(UserFacingError.message(for: error))
        }
    }
}
