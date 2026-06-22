import XCTest
import SwiftUI
@testable import JobTracker

final class JTColorsTests: XCTestCase {
    func testAccentCyanMatchesSpecHex() {
        let expected = Color(red: 0x01 / 255, green: 0x8C / 255, blue: 0xB7 / 255)
        XCTAssertEqual(JTColors.accentCyan, expected)
    }

    func testAllSemanticColorsAreDistinct() {
        let colors: [Color] = [
            JTColors.primaryNavy, JTColors.deepNavy, JTColors.accentCyan, JTColors.accentCyanDark,
            JTColors.appBackground, JTColors.cardBackground, JTColors.textPrimary, JTColors.textSecondary,
            JTColors.success, JTColors.warning, JTColors.danger, JTColors.borderSoft,
        ]
        XCTAssertEqual(colors.count, Set(colors.map { $0.description }).count)
    }
}
