import XCTest
@testable import JobTracker

final class JobApplicationTests: XCTestCase {
    func testCodableRoundTrip() throws {
        let original = JobApplication(
            id: UUID(),
            userId: UUID(),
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

    func testUserIdIsEncodedLowercase() throws {
        let original = JobApplication(
            id: UUID(),
            userId: UUID(),
            companyName: "SNCF Voyageurs",
            jobTitle: "Chef de projet innovation",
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

        let data = try JSONEncoder().encode(original)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let encodedUserId = json?["userId"] as? String

        XCTAssertEqual(encodedUserId, original.userId.uuidString.lowercased())
    }

    func testStatusDbValuesMatchPostgresEnum() {
        XCTAssertEqual(ApplicationStatus.toApply.dbValue, "WISHLIST")
        XCTAssertEqual(ApplicationStatus.applied.dbValue, "APPLIED")
        XCTAssertEqual(ApplicationStatus.interview.dbValue, "INTERVIEW")
        XCTAssertEqual(ApplicationStatus.offer.dbValue, "OFFER")
        XCTAssertEqual(ApplicationStatus.rejected.dbValue, "REJECTED")
    }

    func testStatusDisplayNamesMatchSpec() {
        XCTAssertEqual(ApplicationStatus.toApply.displayName, "À postuler")
        XCTAssertEqual(ApplicationStatus.applied.displayName, "Postulée")
        XCTAssertEqual(ApplicationStatus.interview.displayName, "Entretien")
        XCTAssertEqual(ApplicationStatus.offer.displayName, "Offre")
        XCTAssertEqual(ApplicationStatus.rejected.displayName, "Refusée")
    }

    func testPriorityRawValuesMatchSpec() {
        XCTAssertEqual(ApplicationPriority.low.rawValue, "LOW")
        XCTAssertEqual(ApplicationPriority.medium.rawValue, "MEDIUM")
        XCTAssertEqual(ApplicationPriority.high.rawValue, "HIGH")
    }
}
