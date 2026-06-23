import Foundation

@Observable
@MainActor
final class DashboardViewModel {
    enum LoadState: Equatable {
        case loading
        case loaded
        case error(String)
    }

    private(set) var applications: [JobApplication] = []
    private(set) var state: LoadState = .loading
    private var hasLoaded = false

    var totalCount: Int { applications.count }

    var inProgressCount: Int {
        applications.filter { $0.status == .applied || $0.status == .interview }.count
    }

    var interviewCount: Int {
        applications.filter { $0.status == .interview }.count
    }

    var offerCount: Int {
        applications.filter { $0.status == .offer }.count
    }

    var conversionRate: Int {
        guard totalCount > 0 else { return 0 }
        let advanced = applications.filter { $0.status == .interview || $0.status == .offer }.count
        return Int((Double(advanced) / Double(totalCount) * 100).rounded())
    }

    var weeklyGoalTarget: Int { 10 }

    var weeklyApplicationsCount: Int {
        applications.filter { application in
            guard let appliedAt = application.appliedAt else { return false }
            return Calendar.current.isDate(appliedAt, equalTo: Date(), toGranularity: .weekOfYear)
        }.count
    }

    var weeklyGoalProgress: Double {
        min(Double(weeklyApplicationsCount) / Double(weeklyGoalTarget), 1)
    }

    var pipelineCounts: [(status: ApplicationStatus, count: Int)] {
        ApplicationStatus.allCases.map { status in
            (status, applications.filter { $0.status == status }.count)
        }
    }

    var actions: [DashboardAction] {
        DashboardActionBuilder.build(
            applications: applications,
            weeklyApplicationsCount: weeklyApplicationsCount,
            weeklyGoalTarget: weeklyGoalTarget
        )
    }

    func load(force: Bool = false) async {
        guard force || !hasLoaded else { return }
        if !hasLoaded {
            state = .loading
        }
        do {
            applications = try await ApplicationService.shared.fetchAll()
            state = .loaded
            hasLoaded = true
        } catch {
            state = .error(UserFacingError.message(for: error))
        }
    }
}
