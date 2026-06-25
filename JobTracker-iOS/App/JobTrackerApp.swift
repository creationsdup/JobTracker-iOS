import SwiftUI

@main
struct JobTrackerApp: App {
    @State private var sessionManager = SessionManager.shared

    init() {
        JTNavigationBarAppearance.configure()
        JTTabBarAppearance.configure()
        Self.configureImageCache()
    }

    /// Give `URLSession.shared` (used by `AsyncImage` for company favicons) a generous
    /// on-disk + in-memory cache so logos aren't re-fetched on every scroll.
    private static func configureImageCache() {
        URLCache.shared = URLCache(
            memoryCapacity: 32 * 1024 * 1024,
            diskCapacity: 128 * 1024 * 1024
        )
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if sessionManager.isLoading {
                    ProgressView()
                } else if sessionManager.isAuthenticated {
                    MainTabView()
                } else {
                    LoginView()
                }
            }
            .tint(JTColors.accentCyan)
        }
    }
}
