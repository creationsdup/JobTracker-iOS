import SwiftUI

@main
struct JobTrackerApp: App {
    @State private var sessionManager = SessionManager.shared

    init() {
        JTNavigationBarAppearance.configure()
        JTTabBarAppearance.configure()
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
