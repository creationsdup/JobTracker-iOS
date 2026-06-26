import XCTest
@testable import JobTracker

@MainActor
final class CVListViewModelTests: XCTestCase {
    private func docs() -> [CVDocument] {
        [
            .sampleForTests(fileName: "CV Data Engineer.pdf"),
            .sampleForTests(fileName: "Lettre Airbus.docx"),
            .sampleForTests(fileName: "cv_pmo.pdf"),
        ]
    }

    func testFilterEmptyReturnsAll() {
        XCTAssertEqual(CVListViewModel.filter(docs(), searchText: "").count, 3)
    }

    func testFilterMatchesFileNameCaseInsensitive() {
        let result = CVListViewModel.filter(docs(), searchText: "cv")
        XCTAssertEqual(result.count, 2)
    }

    func testFilterNoMatch() {
        XCTAssertTrue(CVListViewModel.filter(docs(), searchText: "thales").isEmpty)
    }
}
