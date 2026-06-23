import Foundation

/// Builds the Dashboard's ordered list of "Prochaines actions" reminders from
/// the user's applications. Pure function — no I/O, no view-model state — so
/// the three reminder rules (follow-up, interview prep, weekly goal shortfall)
/// can be tested directly without a running view model or network access.
enum DashboardActionBuilder {
    static func build(
        applications: [JobApplication],
        weeklyApplicationsCount: Int,
        weeklyGoalTarget: Int,
        now: Date = Date()
    ) -> [DashboardAction] {
        var actions: [DashboardAction] = []

        if let followUp = nextFollowUpApplication(in: applications), let date = followUp.nextFollowUpAt {
            actions.append(
                DashboardAction(
                    id: UUID(),
                    iconName: "sparkles",
                    tint: JTColors.amber,
                    title: "Relancer \(followUp.companyName)",
                    subtitle: "Relance prévue \(relativeDateFormatter.localizedString(for: date, relativeTo: now))"
                )
            )
        }

        let interviewCount = applications.filter { $0.status == .interview }.count
        if interviewCount > 0 {
            actions.append(
                DashboardAction(
                    id: UUID(),
                    iconName: "target",
                    tint: JTColors.teal,
                    title: "Préparer un entretien",
                    subtitle: interviewCount == 1
                        ? "1 entretien en cours"
                        : "\(interviewCount) entretiens en cours"
                )
            )
        }

        if weeklyApplicationsCount < weeklyGoalTarget {
            actions.append(
                DashboardAction(
                    id: UUID(),
                    iconName: "paperplane.fill",
                    tint: JTColors.sky,
                    title: "Envoyer une candidature",
                    subtitle: "\(weeklyApplicationsCount)/\(weeklyGoalTarget) cette semaine"
                )
            )
        }

        return Array(actions.prefix(3))
    }

    private static func nextFollowUpApplication(in applications: [JobApplication]) -> JobApplication? {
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
}
