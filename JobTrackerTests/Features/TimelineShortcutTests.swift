import XCTest
@testable import JobTracker

final class TimelineShortcutTests: XCTestCase {
    func testStepStatusMapping() {
        XCTAssertEqual(TimelineShortcut.applicationSent.stepStatus, .completed)
        XCTAssertEqual(TimelineShortcut.acknowledgement.stepStatus, .completed)
        XCTAssertEqual(TimelineShortcut.offer.stepStatus, .completed)
        XCTAssertEqual(TimelineShortcut.hrInterview.stepStatus, .inProgress)
        XCTAssertEqual(TimelineShortcut.managerInterview.stepStatus, .inProgress)
        XCTAssertEqual(TimelineShortcut.test.stepStatus, .inProgress)
        XCTAssertEqual(TimelineShortcut.custom.stepStatus, .inProgress)
        XCTAssertEqual(TimelineShortcut.rejection.stepStatus, .cancelled)
    }

    func testApplicationStatusMapping() {
        XCTAssertEqual(TimelineShortcut.applicationSent.applicationStatus, .applied)
        XCTAssertEqual(TimelineShortcut.hrInterview.applicationStatus, .interview)
        XCTAssertEqual(TimelineShortcut.managerInterview.applicationStatus, .interview)
        XCTAssertEqual(TimelineShortcut.test.applicationStatus, .interview)
        XCTAssertEqual(TimelineShortcut.offer.applicationStatus, .offer)
        XCTAssertEqual(TimelineShortcut.rejection.applicationStatus, .rejected)
        // These two intentionally leave the application status unchanged.
        XCTAssertNil(TimelineShortcut.acknowledgement.applicationStatus)
        XCTAssertNil(TimelineShortcut.custom.applicationStatus)
    }

    func testEveryShortcutHasTitleAndSubtitle() {
        for shortcut in TimelineShortcut.allCases {
            XCTAssertFalse(shortcut.title.isEmpty)
            XCTAssertFalse(shortcut.subtitle.isEmpty)
            XCTAssertFalse(shortcut.emoji.isEmpty)
        }
    }
}
