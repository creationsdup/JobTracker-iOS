import SwiftUI
import UIKit

/// Configures the system tab bar once at launch so the active tab icon/label use
/// the exact design-system blue and the inactive ones use `textSecondary`, instead
/// of relying on the system's close-but-not-quite default gray.
///
/// `activeTint` is a literal, not `JTColors.accentCyan` — the navbar is explicitly
/// out of scope for palette changes, so this is decoupled from the token on purpose.
enum JTTabBarAppearance {
    private static let activeTint = UIColor(red: 0x5B / 255, green: 0x8F / 255, blue: 0xD4 / 255, alpha: 1)

    static func configure() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()

        appearance.stackedLayoutAppearance.selected.iconColor = activeTint
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: activeTint]
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(JTColors.textSecondary)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(JTColors.textSecondary)]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
