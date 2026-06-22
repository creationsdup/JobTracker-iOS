import SwiftUI

@main
struct JobTrackerApp: App {
    @State private var sessionManager = SessionManager.shared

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
