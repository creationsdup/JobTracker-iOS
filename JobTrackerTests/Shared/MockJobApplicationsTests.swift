import XCTest
@testable import JobTracker

final class MockJobApplicationsTests: XCTestCase {
    func testAllStatusesAreRepresented() {
        let statuses = Set(MockJobApplications.all.map(\.status))
        XCTAssertEqual(statuses, Set(ApplicationStatus.allCases.filter { $0 != .archived }))
    }

    func testNotEmpty() {
        XCTAssertFalse(MockJobApplications.all.isEmpty)
    }
}
