import SwiftUI

enum JTColors {
    static let primaryNavy = Color(hex: 0x003858)
    static let deepNavy = Color(hex: 0x002D45)
    static let accentCyan = Color(hex: 0x018CB7)
    static let accentCyanDark = Color(hex: 0x0F7CA2)
    static let appBackground = Color(hex: 0xF5F9FB)
    static let cardBackground = Color(hex: 0xFFFFFF)
    static let textPrimary = Color(hex: 0x0F172A)
    static let textSecondary = Color(hex: 0x607A89)
    static let borderSoft = Color(hex: 0xD6E1E8)
    static let success = Color(hex: 0x10B981)
    static let warning = Color(hex: 0xF59E0B)
    static let danger = Color(hex: 0xEF4444)
    /// Soft tint used for unselected chips and tag backgrounds (replaces the old solid `lightBlue`).
    static let chipBackground = accentCyan.opacity(0.12)
}
