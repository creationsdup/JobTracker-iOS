import XCTest
@testable import JobTracker

final class LibraryGroupingTests: XCTestCase {
    private func item(_ type: LibraryItemType, sourceCvId: UUID? = nil) -> JobTracker.LibraryItem {
        JobTracker.LibraryItem(id: UUID(), userId: UUID(), type: type, title: "T", organization: "O", location: nil, startDate: Date(timeIntervalSince1970: 0), endDate: nil, current: true, description: nil, skills: [], subsection: nil, sourceCvId: sourceCvId, createdAt: Date(timeIntervalSince1970: 0))
    }

    func testGroupedKeepsTypeOrderAndOmitsEmpty() {
        let items: [JobTracker.LibraryItem] = [item(.education), item(.work), item(.work)]
        let groups = LibraryViewModel.grouped(items)
        XCTAssertEqual(groups.map(\.type), [.work, .education])
        XCTAssertEqual(groups[0].items.count, 2)
    }

    func testSourceNameResolvesFromMap() {
        let cvId = UUID()
        let names = [cvId: "CV Data.pdf"]
        XCTAssertEqual(LibraryViewModel.sourceName(for: item(.work, sourceCvId: cvId), names: names), "CV Data.pdf")
        XCTAssertNil(LibraryViewModel.sourceName(for: item(.work), names: names))
        XCTAssertNil(LibraryViewModel.sourceName(for: item(.work, sourceCvId: UUID()), names: names))
    }
}
