import XCTest
@testable import JobTracker

final class LibraryItemTests: XCTestCase {
    func testCodableRoundTrip() throws {
        let original = LibraryItem(
            id: UUID(),
            type: .experience,
            title: "Chargé de gouvernance de projets innovants",
            subtitle: "Airbus",
            description: "Pilotage de projets transverses",
            startDate: Date(timeIntervalSince1970: 0),
            endDate: nil
        )

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(LibraryItem.self, from: data)

        XCTAssertEqual(decoded, original)
    }

    func testAllTypesAreCovered() {
        XCTAssertEqual(LibraryItemType.allCases.count, 6)
    }
}
