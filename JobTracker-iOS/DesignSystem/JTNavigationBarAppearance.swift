import SwiftUI
import UIKit

/// Configures the system navigation bar's large-title style once at launch, so any
/// screen using `.navigationBarTitleDisplayMode(.large)` matches `JTTypography.pageTitle`
/// (softer semibold weight, smaller size) instead of the heavier system default —
/// keeping it consistent with the custom page headers used everywhere else.
enum JTNavigationBarAppearance {
    static func configure() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.largeTitleTextAttributes = [
            .font: pageTitleFont,
            .foregroundColor: UIColor(JTColors.textPrimary)
        ]

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
    }

    private static var pageTitleFont: UIFont {
        let base = UIFont.systemFont(ofSize: 26, weight: .semibold)
        guard let descriptor = base.fontDescriptor.withDesign(.rounded) else { return base }
        return UIFont(descriptor: descriptor, size: 26)
    }
}
