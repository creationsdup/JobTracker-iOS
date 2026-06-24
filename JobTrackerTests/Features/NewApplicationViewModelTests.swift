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

    func testNewApplicationDefaultsToAIMode() {
        let viewModel = NewApplicationViewModel()

        XCTAssertEqual(viewModel.formMode, .ai)
        XCTAssertFalse(viewModel.hasFilledForm)
    }

    func testEditingModeSkipsAIModeEntirely() {
        let application = JobApplication(
            id: UUID(),
            userId: UUID(),
            companyName: "Airbus",
            jobTitle: "PMO Innovation",
            status: .interview,
            priority: .high,
            location: nil,
            contractType: nil,
            salary: nil,
            offerURL: nil,
            appliedAt: nil,
            nextFollowUpAt: nil,
            notes: nil,
            createdAt: Date(timeIntervalSince1970: 0),
            updatedAt: Date(timeIntervalSince1970: 0)
        )

        let viewModel = NewApplicationViewModel(application: application)

        XCTAssertEqual(viewModel.formMode, .manual)
    }

    func testApplyAIResultMapsFieldsAndLeavesOthersUntouched() {
        let viewModel = NewApplicationViewModel()
        viewModel.salary = "50k€"
        viewModel.priority = .high
        viewModel.aiURLInput = "https://example.com/offer/123"

        let result = JobOfferAnalysis(
            company: "Decathlon",
            position: "Chargé de gouvernance de projets innovants",
            location: "Lille",
            contractType: "CDI",
            notes: "Résumé de l'offre.",
            companyWebsite: "decathlon.com"
        )

        viewModel.applyAIResult(result)

        XCTAssertEqual(viewModel.companyName, "Decathlon")
        XCTAssertEqual(viewModel.jobTitle, "Chargé de gouvernance de projets innovants")
        XCTAssertEqual(viewModel.location, "Lille")
        XCTAssertEqual(viewModel.contractType, "CDI")
        XCTAssertEqual(viewModel.notes, "Résumé de l'offre.")
        XCTAssertEqual(viewModel.offerURL, "https://example.com/offer/123")
        XCTAssertTrue(viewModel.hasFilledForm)
        // Untouched by AI:
        XCTAssertEqual(viewModel.salary, "50k€")
        XCTAssertEqual(viewModel.priority, .high)
    }

    func testApplyAIResultTreatsNullOptionalFieldsAsEmptyStrings() {
        let viewModel = NewApplicationViewModel()
        viewModel.aiURLInput = "https://example.com/offer/123"

        let result = JobOfferAnalysis(
            company: "Decathlon",
            position: "Chargé de gouvernance de projets innovants",
            location: nil,
            contractType: nil,
            notes: nil,
            companyWebsite: nil
        )

        viewModel.applyAIResult(result)

        XCTAssertEqual(viewModel.location, "")
        XCTAssertEqual(viewModel.contractType, "")
        XCTAssertEqual(viewModel.notes, "")
    }

    func testResetAIToIdleClearsResultButKeepsURLAndFormValues() {
        let viewModel = NewApplicationViewModel()
        viewModel.aiURLInput = "https://example.com/offer/123"
        viewModel.applyAIResult(JobOfferAnalysis(
            company: "Decathlon",
            position: "Chargé de gouvernance",
            location: "Lille",
            contractType: "CDI",
            notes: "Résumé.",
            companyWebsite: nil
        ))

        viewModel.resetAIToIdle()

        XCTAssertFalse(viewModel.hasFilledForm)
        XCTAssertEqual(viewModel.aiURLInput, "https://example.com/offer/123")
        XCTAssertEqual(viewModel.companyName, "Decathlon")
        switch viewModel.aiState {
        case .idle: break
        default: XCTFail("Expected .idle, got \(viewModel.aiState)")
        }
    }
}
