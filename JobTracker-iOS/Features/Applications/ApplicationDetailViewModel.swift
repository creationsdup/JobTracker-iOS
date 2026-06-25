import Foundation
import os.log

@Observable
@MainActor
final class ApplicationDetailViewModel {
    private let logger = Logger(subsystem: "com.maeldupin.jobtracker", category: "application-detail")

    enum LoadState: Equatable {
        case loading
        case loaded
        case error(String)
    }

    private(set) var steps: [TimelineStep] = []
    private(set) var state: LoadState = .loading
    private(set) var isUpdatingStatus = false
    private(set) var isSavingStep = false
    var errorMessage: String?

    func load(applicationId: UUID) async {
        state = .loading
        do {
            steps = try await TimelineService.shared.fetchSteps(applicationId: applicationId)
            state = .loaded
        } catch {
            state = .error(UserFacingError.message(for: error))
        }
    }

    func updateStatus(_ status: ApplicationStatus, for application: JobApplication) async -> JobApplication? {
        guard application.status != status else { return application }

        errorMessage = nil
        isUpdatingStatus = true
        defer { isUpdatingStatus = false }

        var updatedApplication = application
        updatedApplication.status = status
        updatedApplication.updatedAt = Date()
        if status == .toApply {
            updatedApplication.appliedAt = nil
        } else if updatedApplication.appliedAt == nil {
            updatedApplication.appliedAt = Date()
        }

        do {
            return try await ApplicationService.shared.update(updatedApplication)
        } catch {
            logger.error("updateStatus failed: \(error.localizedDescription, privacy: .public)")
            errorMessage = UserFacingError.message(for: error)
            return nil
        }
    }

    func saveStep(_ step: TimelineStep) async -> Bool {
        errorMessage = nil
        isSavingStep = true
        defer { isSavingStep = false }

        do {
            let savedStep: TimelineStep
            if steps.contains(where: { $0.id == step.id }) {
                savedStep = try await TimelineService.shared.update(step)
                if let index = steps.firstIndex(where: { $0.id == savedStep.id }) {
                    steps[index] = savedStep
                }
            } else {
                savedStep = try await TimelineService.shared.create(step)
                steps.append(savedStep)
            }
            steps.sort { lhs, rhs in
                if lhs.date == rhs.date { return lhs.order < rhs.order }
                return lhs.date < rhs.date
            }
            return true
        } catch {
            errorMessage = UserFacingError.message(for: error)
            return false
        }
    }

    func deleteStep(_ step: TimelineStep) async {
        guard let index = steps.firstIndex(where: { $0.id == step.id }) else { return }
        let removedStep = steps[index]
        steps.remove(at: index)

        do {
            try await TimelineService.shared.delete(id: removedStep.id)
        } catch {
            steps.insert(removedStep, at: index)
            errorMessage = UserFacingError.message(for: error)
        }
    }

    func nextStepOrder() -> Int {
        (steps.map(\.order).max() ?? 0) + 1
    }

    /// Adds a non-custom shortcut: saves the preset step, then advances the application
    /// status if the shortcut maps to a new one. Returns the (possibly updated) application,
    /// or `nil` if saving the step failed. `.custom` is handled by the view (it opens the editor).
    func addShortcut(_ shortcut: TimelineShortcut, to application: JobApplication) async -> JobApplication? {
        let step = TimelineStep(
            applicationId: application.id,
            title: shortcut.title,
            date: Date(),
            status: shortcut.stepStatus,
            order: nextStepOrder()
        )
        guard await saveStep(step) else { return nil }
        guard let newStatus = shortcut.applicationStatus, application.status != newStatus else {
            return application
        }
        return await updateStatus(newStatus, for: application)
    }
}
