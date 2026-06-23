import XCTest
import SwiftUI
@testable import JobTracker

final class JTColorsTests: XCTestCase {
    func testAccentCyanMatchesSpecHex() {
        let expected = Color(red: 0x21 / 255, green: 0x9E / 255, blue: 0xBC / 255)
        XCTAssertEqual(JTColors.accentCyan, expected)
    }

    /// Two pairs are deliberately equal per the five-color-palette redesign, so each
    /// pair contributes only one token here: `appBackground`/`cardBackground` are both
    /// pure white (cards are set off by border + shadow, not a background-color
    /// difference), and `textPrimary`/`primaryNavy` are both the brand navy (body text
    /// reads as the same navy used for navy-filled surfaces).
    func testAllSemanticColorsAreDistinct() {
        let colors: [Color] = [
            JTColors.primaryNavy, JTColors.deepNavy, JTColors.accentCyan, JTColors.accentCyanDark,
            JTColors.cardBackground, JTColors.textSecondary,
            JTColors.success, JTColors.warning, JTColors.danger, JTColors.borderSoft,
        ]
        XCTAssertEqual(colors.count, Set(colors.map { $0.description }).count)
    }
}
