import XCTest
@testable import JobTracker

final class JobApplicationTests: XCTestCase {
    func testCodableRoundTrip() throws {
        let original = JobApplication(
            id: UUID(),
            companyName: "SNCF Voyageurs",
            jobTitle: "Chef de projet innovation",
            status: .interview,
            priority: .high,
            location: "Paris",
            contractType: "CDI",
            salary: "45k€",
            offerURL: "https://example.com/offer",
            appliedAt: Date(timeIntervalSince1970: 0),
            nextFollowUpAt: Date(timeIntervalSince1970: 1000),
            notes: "Relancer après entretien",
            createdAt: Date(timeIntervalSince1970: 0),
            updatedAt: Date(timeIntervalSince1970: 0)
        )

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(JobApplication.self, from: data)

        XCTAssertEqual(decoded, original)
    }

    func testStatusRawValuesMatchSpec() {
        XCTAssertEqual(ApplicationStatus.toApply.rawValue, "À postuler")
        XCTAssertEqual(ApplicationStatus.applied.rawValue, "Postulée")
        XCTAssertEqual(ApplicationStatus.interview.rawValue, "Entretien")
        XCTAssertEqual(ApplicationStatus.offer.rawValue, "Offre")
        XCTAssertEqual(ApplicationStatus.rejected.rawValue, "Refusée")
        XCTAssertEqual(ApplicationStatus.archived.rawValue, "Archivée")
    }

    func testPriorityRawValuesMatchSpec() {
        XCTAssertEqual(ApplicationPriority.low.rawValue, "Faible")
        XCTAssertEqual(ApplicationPriority.medium.rawValue, "Moyenne")
        XCTAssertEqual(ApplicationPriority.high.rawValue, "Haute")
    }
}
