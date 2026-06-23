import SwiftUI

/// Single source of truth for color, spacing, radius, shadow and typography tokens.
/// Every screen and component should read tokens from here instead of hardcoding
/// hex values, point sizes, or shadow parameters.

enum JTColors {
    // MARK: Raw palette
    static let navy = Color(hex: 0x023047)
    static let teal = Color(hex: 0x219EBC)
    static let sky = Color(hex: 0x8ECAE6)
    static let amber = Color(hex: 0xFFB703)
    static let orange = Color(hex: 0xFB8500)

    // MARK: Brand
    static let pastelBlue = Color(hex: 0x5B8FD4)
    static let accentCyan = teal
    static let accentCyanDark = Color(hex: 0x1A7E96)
    static let accent = Color(hex: 0xE9695C)

    static let gradientBlueStart = Color(hex: 0x7BB0E4)
    static let gradientBlueEnd = Color(hex: 0xA8C8E8)
    static let primaryGradient = LinearGradient(
        colors: [navy, teal],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    /// Cool-to-warm gradient used for progress bars that represent a rate or score (e.g. response rate).
    static let responseGradient = LinearGradient(
        colors: [teal, orange],
        startPoint: .leading,
        endPoint: .trailing
    )

    // MARK: App background
    static let appBackground = Color.white

    // MARK: Icon tints (deprecated — being migrated off in Tasks 4-11, deleted in Task 12)
    static let softBlue = Color(hex: 0xE3EEFB)
    static let mint = Color(hex: 0xDDF3E4)
    static let softPeach = Color(hex: 0xFBE4D8)
    static let lavender = Color(hex: 0xECE6FB)
    static let peach = softPeach

    // MARK: Neutrals
    static let primaryNavy = navy
    static let deepNavy = Color(hex: 0x011C2A)
    static let textPrimary = navy
    /// Darkened from an earlier #8A93A5 (~3:1 on white, fails WCAG AA) to meet the
    /// 4.5:1 minimum for normal-size text since this is used for body copy, not just captions.
    static let textSecondary = Color(hex: 0x4F5A72)
    static let borderSoft = Color(hex: 0xE2E8F0)

    // MARK: Surfaces
    static let cardBackground = Color(hex: 0xFFFFFF)
    static let glassFill = Color.white.opacity(0.78)
    static let glassBorder = Color.white.opacity(0.9)
    static let chipBackground = sky.opacity(0.35)

    // MARK: Status
    static let success = Color(hex: 0x16A34A)
    static let warning = amber
    static let danger = Color(hex: 0xDC2626)
    /// Darker red used wherever `danger` appears as text on a light/tinted background
    /// (status badge, error messages) — the base `danger` hue is too light there, below AA.
    static let dangerText = Color(hex: 0xB23B36)

    static func statusTint(_ status: ApplicationStatus) -> Color {
        switch status {
        case .toApply: sky.opacity(0.35)
        case .applied: teal.opacity(0.16)
        case .interview: amber.opacity(0.18)
        case .offer: success.opacity(0.16)
        case .rejected: danger.opacity(0.13)
        }
    }

    static func statusText(_ status: ApplicationStatus) -> Color {
        switch status {
        case .rejected: dangerText
        case .offer: Color(hex: 0x167A52)
        case .interview: Color(hex: 0x9A6400)
        default: textPrimary
        }
    }

    static func priorityTint(_ priority: ApplicationPriority) -> Color {
        switch priority {
        case .low: sky.opacity(0.30)
        case .medium: amber.opacity(0.20)
        case .high: orange.opacity(0.20)
        }
    }
}

enum JTSpacing {
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 16
    static let l: CGFloat = 24
    static let xl: CGFloat = 32
}

enum JTRadius {
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
    static let xl: CGFloat = 24
}

struct JTShadowStyle {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat

    /// The app's one diffuse "soft" shadow, used for resting cards and surfaces.
    static let card = JTShadowStyle(color: Color(hex: 0x1E325A).opacity(0.06), radius: 12, x: 0, y: 8)
    /// Slightly more present, for elements that should feel raised above the background (tab bar, primary actions).
    static let floating = JTShadowStyle(color: Color(hex: 0x1E325A).opacity(0.10), radius: 16, x: 0, y: 10)
}

extension View {
    func jtShadow(_ style: JTShadowStyle) -> some View {
        shadow(color: style.color, radius: style.radius, x: style.x, y: style.y)
    }
}

extension AnyTransition {
    /// The shared "card appearing" transition: a gentle fade + scale, used whenever
    /// a card is inserted or removed (initial load, filtering, list edits).
    static var jtCardAppear: AnyTransition {
        .opacity.combined(with: .scale(scale: 0.96, anchor: .center))
    }
}

enum JTLayout {
    /// Horizontal margin applied to every screen's content.
    static let screenHorizontalPadding: CGFloat = JTSpacing.m
    /// Space below the navigation bar, above a screen's first section.
    static let screenTopPadding: CGFloat = JTSpacing.l
    /// Vertical space between a screen's top-level sections.
    static let sectionSpacing: CGFloat = JTSpacing.l
    /// Space reserved below a screen's scrollable content so it never sits under the tab bar or a fixed footer.
    static let contentBottomClearance: CGFloat = 110
}

/// The app's typographic scale, from largest to smallest. Page-level titles use a
/// softer semibold weight (rather than heavy/black) and a more modest size than the
/// system large title, so headers stay calm and consistent across every screen.
enum JTTypography {
    /// The "JobTracker" wordmark — used once, on the login/sign-up screens. The only
    /// style allowed to be heavier than `pageTitle`.
    static let brand = Font.system(size: 30, weight: .bold, design: .rounded)
    /// A screen's main header (e.g. "Bonjour Maël", "Mes candidatures", "Bibliothèque").
    static let pageTitle = Font.system(size: 26, weight: .semibold, design: .rounded)
    /// The secondary line directly under a page title.
    static let subtitle = Font.subheadline
    /// Group headers within a screen ("Statistiques", "Informations"...) and a detail
    /// screen's hero title (e.g. a company name).
    static let sectionTitle = Font.system(size: 19, weight: .semibold, design: .rounded)
    /// Titles inside cards and list rows.
    static let cardTitle = Font.headline.weight(.semibold)
    /// A prominent number standing in for a label (KPI values, summary metrics).
    static let statValue = Font.system(size: 24, weight: .semibold, design: .rounded)
    /// Default body copy.
    static let body = Font.body
    static let caption = Font.caption
    /// Small uppercase labels ("PROCHAINE ACTION"...).
    static let eyebrow = Font.caption2.weight(.semibold)
}
