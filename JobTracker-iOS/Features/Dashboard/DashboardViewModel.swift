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

    var nextActionTitle: String {
        if let followUp = nextFollowUpApplication {
            return "Relancer \(followUp.companyName)"
        }
        if applications.isEmpty {
            return "Ajouter votre première candidature"
        }
        return "Préparer la prochaine candidature"
    }

    var nextActionSubtitle: String {
        if let followUp = nextFollowUpApplication, let date = followUp.nextFollowUpAt {
            return "Relance prévue \(Self.relativeDateFormatter.localizedString(for: date, relativeTo: Date()))"
        }
        if applications.isEmpty {
            return "Créez une candidature pour démarrer votre suivi."
        }
        return "Gardez votre pipeline actif avec une action concrète aujourd'hui."
    }

    var recentApplications: [JobApplication] {
        Array(applications.prefix(3))
    }

    var todayActions: [String] {
        var actions: [String] = []
        if let followUp = nextFollowUpApplication {
            actions.append("Relancer \(followUp.companyName)")
        }
        if interviewCount > 0 {
            actions.append("Préparer un entretien")
        }
        if weeklyApplicationsCount < weeklyGoalTarget {
            actions.append("Envoyer une candidature")
        }
        return Array(actions.prefix(3))
    }

    private var nextFollowUpApplication: JobApplication? {
        applications
            .filter { $0.status != .rejected && $0.status != .offer }
            .compactMap { application -> (JobApplication, Date)? in
                guard let date = application.nextFollowUpAt else { return nil }
                return (application, date)
            }
            .sorted { $0.1 < $1.1 }
            .first?
            .0
    }

    private static let relativeDateFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.unitsStyle = .full
        return formatter
    }()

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
