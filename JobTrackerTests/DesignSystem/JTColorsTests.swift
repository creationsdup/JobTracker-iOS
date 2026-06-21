import XCTest
import SwiftUI
@testable import JobTracker

final class JTColorsTests: XCTestCase {
    func testAccentBlueMatchesSpecHex() {
        let expected = Color(red: 0x00 / 255, green: 0x8D / 255, blue: 0xB8 / 255)
        XCTAssertEqual(JTColors.accentBlue, expected)
    }

    func testAllSemanticColorsAreDistinct() {
        let colors: [Color] = [
            JTColors.navyDark, JTColors.deepBlue, JTColors.accentBlue, JTColors.lightBlue,
            JTColors.background, JTColors.textPrimary, JTColors.textSecondary,
            JTColors.success, JTColors.warning, JTColors.danger, JTColors.border,
        ]
        XCTAssertEqual(colors.count, Set(colors.map { $0.description }).count)
    }
}
