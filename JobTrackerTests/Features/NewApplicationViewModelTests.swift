import XCTest
@testable import JobTracker

@MainActor
final class NewApplicationViewModelTests: XCTestCase {
    func testEditingModePrefillsFieldsFromApplication() {
        let application = JobApplication(
            id: UUID(),
            userId: UUID(),
            companyName: "Airbus",
            jobTitle: "PMO Innovation",
            status: .interview,
            priority: .high,
            location: "Toulouse",
            contractType: "CDI",
            salary: "48k€",
            offerURL: "https://example.com/job",
            appliedAt: Date(timeIntervalSince1970: 10),
            nextFollowUpAt: Date(timeIntervalSince1970: 20),
            notes: "Entretien RH à préparer",
            createdAt: Date(timeIntervalSince1970: 1),
            updatedAt: Date(timeIntervalSince1970: 2)
        )

        let viewModel = NewApplicationViewModel(application: application)

        XCTAssertTrue(viewModel.isEditing)
        XCTAssertEqual(viewModel.companyName, "Airbus")
        XCTAssertEqual(viewModel.jobTitle, "PMO Innovation")
        XCTAssertEqual(viewModel.status, .interview)
        XCTAssertEqual(viewModel.priority, .high)
        XCTAssertEqual(viewModel.location, "Toulouse")
        XCTAssertEqual(viewModel.contractType, "CDI")
        XCTAssertEqual(viewModel.salary, "48k€")
        XCTAssertEqual(viewModel.offerURL, "https://example.com/job")
        XCTAssertEqual(viewModel.nextFollowUpAt, Date(timeIntervalSince1970: 20))
        XCTAssertEqual(viewModel.notes, "Entretien RH à préparer")
    }

    func testStepOneValidationTrimsWhitespace() {
        let viewModel = NewApplicationViewModel()

        viewModel.companyName = "   "
        viewModel.jobTitle = "Product Manager"

        XCTAssertFalse(viewModel.canContinueFromStep1)

        viewModel.companyName = "SNCF"

        XCTAssertTrue(viewModel.canContinueFromStep1)
    }
}
