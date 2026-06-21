import Foundation

@Observable
final class DashboardViewModel {
    enum LoadState: Equatable {
        case loading
        case loaded
        case error(String)
    }

    private(set) var applications: [JobApplication] = []
    private(set) var state: LoadState = .loading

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

    var pipelineCounts: [(status: ApplicationStatus, count: Int)] {
        ApplicationStatus.allCases.map { status in
            (status, applications.filter { $0.status == status }.count)
        }
    }

    func load() async {
        state = .loading
        do {
            applications = try await ApplicationService.shared.fetchAll()
            state = .loaded
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
