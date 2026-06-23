import XCTest
@testable import JobTracker

final class DashboardActionBuilderTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)

    private func makeApplication(
        status: ApplicationStatus,
        nextFollowUpAt: Date? = nil,
        companyName: String = "Airbus"
    ) -> JobApplication {
        JobApplication(
            id: UUID(),
            userId: UUID(),
            companyName: companyName,
            jobTitle: "PMO Innovation",
            status: status,
            priority: .medium,
            location: nil,
            contractType: nil,
            salary: nil,
            offerURL: nil,
            appliedAt: nil,
            nextFollowUpAt: nextFollowUpAt,
            notes: nil,
            createdAt: now,
            updatedAt: now
        )
    }

    private func expectedRelativeString(for date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: now)
    }

    func testReturnsEmptyArrayWhenNoConditionsApply() {
        let actions = DashboardActionBuilder.build(
            applications: [],
            weeklyApplicationsCount: 10,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertTrue(actions.isEmpty)
    }

    func testReturnsFollowUpActionWhenNextFollowUpDateSet() {
        let followUpDate = now.addingTimeInterval(86_400)
        let application = makeApplication(status: .applied, nextFollowUpAt: followUpDate, companyName: "Airbus")

        let actions = DashboardActionBuilder.build(
            applications: [application],
            weeklyApplicationsCount: 10,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertEqual(actions.count, 1)
        XCTAssertEqual(actions[0].iconName, "sparkles")
        XCTAssertEqual(actions[0].title, "Relancer Airbus")
        XCTAssertEqual(actions[0].subtitle, "Relance prévue \(expectedRelativeString(for: followUpDate))")
    }

    func testFollowUpExcludesRejectedAndOfferStatuses() {
        let rejected = makeApplication(status: .rejected, nextFollowUpAt: now.addingTimeInterval(86_400))
        let offer = makeApplication(status: .offer, nextFollowUpAt: now.addingTimeInterval(86_400))

        let actions = DashboardActionBuilder.build(
            applications: [rejected, offer],
            weeklyApplicationsCount: 10,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertTrue(actions.isEmpty)
    }

    func testFollowUpPicksEarliestDate() {
        let later = makeApplication(status: .applied, nextFollowUpAt: now.addingTimeInterval(2 * 86_400), companyName: "Thales")
        let earlier = makeApplication(status: .applied, nextFollowUpAt: now.addingTimeInterval(86_400), companyName: "Airbus")

        let actions = DashboardActionBuilder.build(
            applications: [later, earlier],
            weeklyApplicationsCount: 10,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertEqual(actions.count, 1)
        XCTAssertEqual(actions[0].title, "Relancer Airbus")
    }

    func testReturnsInterviewPrepActionWhenInterviewCountPositive() {
        let application = makeApplication(status: .interview)

        let actions = DashboardActionBuilder.build(
            applications: [application],
            weeklyApplicationsCount: 10,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertEqual(actions.count, 1)
        XCTAssertEqual(actions[0].iconName, "target")
        XCTAssertEqual(actions[0].title, "Préparer un entretien")
        XCTAssertEqual(actions[0].subtitle, "1 entretien en cours")
    }

    func testPluralizesInterviewSubtitleForMultipleInterviews() {
        let applications = [
            makeApplication(status: .interview, companyName: "Airbus"),
            makeApplication(status: .interview, companyName: "Thales")
        ]

        let actions = DashboardActionBuilder.build(
            applications: applications,
            weeklyApplicationsCount: 10,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertEqual(actions.count, 1)
        XCTAssertEqual(actions[0].subtitle, "2 entretiens en cours")
    }

    func testReturnsWeeklyGoalActionWhenBelowTarget() {
        let actions = DashboardActionBuilder.build(
            applications: [],
            weeklyApplicationsCount: 3,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertEqual(actions.count, 1)
        XCTAssertEqual(actions[0].iconName, "paperplane.fill")
        XCTAssertEqual(actions[0].title, "Envoyer une candidature")
        XCTAssertEqual(actions[0].subtitle, "3/10 cette semaine")
    }

    func testCapsAtThreeActionsAndOrdersFollowUpInterviewGoal() {
        let applications = [
            makeApplication(status: .applied, nextFollowUpAt: now.addingTimeInterval(86_400), companyName: "Airbus"),
            makeApplication(status: .interview, companyName: "Thales")
        ]

        let actions = DashboardActionBuilder.build(
            applications: applications,
            weeklyApplicationsCount: 3,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertEqual(actions.count, 3)
        XCTAssertEqual(actions[0].title, "Relancer Airbus")
        XCTAssertEqual(actions[1].title, "Préparer un entretien")
        XCTAssertEqual(actions[2].title, "Envoyer une candidature")
    }
}
