import XCTest
import SwiftUI
@testable import JobTracker

final class CVDocumentUITests: XCTestCase {
    func testValidateAcceptsPdfAndDocxUnderLimit() {
        XCTAssertNil(CVImport.validate(fileName: "cv.pdf", fileSize: 1_000))
        XCTAssertNil(CVImport.validate(fileName: "CV_Final.DOCX", fileSize: 5_242_880))
    }

    func testValidateRejectsUnsupportedFormat() {
        XCTAssertEqual(CVImport.validate(fileName: "cv.txt", fileSize: 10), .unsupportedFormat)
    }

    func testValidateRejectsTooLarge() {
        XCTAssertEqual(CVImport.validate(fileName: "cv.pdf", fileSize: 5_242_881), .tooLarge)
    }

    func testFileTypeFromName() {
        XCTAssertEqual(CVImport.fileType(for: "a.pdf"), .pdf)
        XCTAssertEqual(CVImport.fileType(for: "a.docx"), .docx)
    }

    func testScoreToneThresholds() {
        XCTAssertEqual(CVScoreTone(score: 80), .success)
        XCTAssertEqual(CVScoreTone(score: 50), .warning)
        XCTAssertEqual(CVScoreTone(score: 49), .danger)
    }

    func testFormattedSizeIsNonEmpty() {
        let cv = CVDocument.sampleForTests(fileSize: 1_500_000)
        XCTAssertFalse(cv.formattedSize.isEmpty)
    }

    func testStoragePathLowercasesIdsAndKeepsFileName() {
        let user = UUID(uuidString: "AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA")!
        let cv = UUID(uuidString: "BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB")!
        let path = CVService.storagePath(userId: user, cvId: cv, fileName: "Mon CV.pdf")
        XCTAssertEqual(path, "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa/bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb/Mon CV.pdf")
    }
}

extension CVDocument {
    static func sampleForTests(fileSize: Int = 1000, status: CVStatus = .active, atsScore: Int? = nil, fileType: CVFileType = .pdf, fileName: String = "cv.pdf") -> CVDocument {
        CVDocument(id: UUID(), userId: UUID(), fileName: fileName, filePath: "u/c/\(fileName)", fileType: fileType, fileSize: fileSize, status: status, atsScore: atsScore, createdAt: Date(timeIntervalSince1970: 0), updatedAt: Date(timeIntervalSince1970: 0))
    }
}
