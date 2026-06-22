import XCTest
@testable import JobTracker

final class LibraryItemTests: XCTestCase {
    func testCodableRoundTrip() throws {
        let original = LibraryItem(
            id: UUID(),
            userId: UUID(),
            type: .work,
            title: "Chargé de gouvernance de projets innovants",
            organization: "Airbus",
            location: "Toulouse",
            startDate: Date(timeIntervalSince1970: 0),
            endDate: nil,
            current: true,
            description: "Pilotage de projets transverses",
            skills: ["Gestion de projet", "PMO"],
            subsection: nil,
            sourceCvId: nil,
            createdAt: Date(timeIntervalSince1970: 0)
        )

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(LibraryItem.self, from: data)

        XCTAssertEqual(decoded, original)
    }

    func testAllTypesAreCovered() {
        XCTAssertEqual(LibraryItemType.allCases.count, 5)
    }
}
