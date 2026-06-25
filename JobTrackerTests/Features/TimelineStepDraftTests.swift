import XCTest
@testable import JobTracker

final class TimelineStepDraftTests: XCTestCase {
    func testStepTrimsTitleAndNilsEmptyTimeAndNotes() {
        var draft = TimelineStepDraft(
            applicationId: UUID(),
            title: "  Entretien RH  ",
            status: .inProgress,
            order: 3
        )
        draft.time = "   "
        draft.notes = ""

        let step = draft.step
        XCTAssertEqual(step.title, "Entretien RH")
        XCTAssertNil(step.time)
        XCTAssertNil(step.notes)
        XCTAssertEqual(step.status, .inProgress)
        XCTAssertEqual(step.order, 3)
    }

    func testStepKeepsNonEmptyTimeAndNotes() {
        var draft = TimelineStepDraft(
            applicationId: UUID(),
            title: "Test technique",
            status: .upcoming,
            order: 1
        )
        draft.time = "14:30"
        draft.notes = "Apporter le portfolio"

        let step = draft.step
        XCTAssertEqual(step.time, "14:30")
        XCTAssertEqual(step.notes, "Apporter le portfolio")
    }

    func testCanSaveRequiresNonBlankTitle() {
        var draft = TimelineStepDraft(applicationId: UUID(), title: "   ", status: .upcoming, order: 0)
        XCTAssertFalse(draft.canSave)
        draft.title = "Relance"
        XCTAssertTrue(draft.canSave)
    }

    func testInitFromStepRoundTripsValues() {
        let original = TimelineStep(
            applicationId: UUID(),
            title: "Offre reçue",
            date: Date(timeIntervalSince1970: 1_000),
            time: "09:00",
            notes: "42k€",
            status: .completed,
            order: 5
        )

        let draft = TimelineStepDraft(step: original)
        XCTAssertEqual(draft.id, original.id)
        XCTAssertEqual(draft.applicationId, original.applicationId)
        XCTAssertEqual(draft.title, "Offre reçue")
        XCTAssertEqual(draft.time, "09:00")
        XCTAssertEqual(draft.notes, "42k€")
        XCTAssertEqual(draft.status, .completed)
        XCTAssertEqual(draft.order, 5)
    }
}
