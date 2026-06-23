import XCTest
@testable import JobTracker

final class JobOfferAnalysisTests: XCTestCase {
    func testDecodesFullResponse() throws {
        let json = """
        {
          "company": "Decathlon",
          "position": "Chargé de gouvernance de projets innovants",
          "location": "Lille",
          "contractType": "CDI",
          "notes": "Decathlon recrute pour piloter des projets innovants.",
          "companyWebsite": "decathlon.com"
        }
        """.data(using: .utf8)!

        let result = try JSONDecoder().decode(JobOfferAnalysis.self, from: json)

        XCTAssertEqual(result.company, "Decathlon")
        XCTAssertEqual(result.position, "Chargé de gouvernance de projets innovants")
        XCTAssertEqual(result.location, "Lille")
        XCTAssertEqual(result.contractType, "CDI")
        XCTAssertEqual(result.notes, "Decathlon recrute pour piloter des projets innovants.")
        XCTAssertEqual(result.companyWebsite, "decathlon.com")
    }

    func testDecodesNullOptionalFields() throws {
        let json = """
        {
          "company": "Decathlon",
          "position": "Chargé de gouvernance de projets innovants",
          "location": null,
          "contractType": null,
          "notes": null,
          "companyWebsite": null
        }
        """.data(using: .utf8)!

        let result = try JSONDecoder().decode(JobOfferAnalysis.self, from: json)

        XCTAssertEqual(result.company, "Decathlon")
        XCTAssertNil(result.location)
        XCTAssertNil(result.contractType)
        XCTAssertNil(result.notes)
        XCTAssertNil(result.companyWebsite)
    }
}
