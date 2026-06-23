import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Accueil", systemImage: "house")
                }
                .tag(0)

            GoalsView()
                .tabItem {
                    Label("Objectifs", systemImage: "target")
                }
                .tag(1)

            ApplicationsListView()
                .tabItem {
                    Label("Candidature", systemImage: "briefcase")
                }
                .tag(2)

            LibraryView()
                .tabItem {
                    Label("Bibliothèque", systemImage: "books.vertical")
                }
                .tag(3)

            ProfileView()
                .tabItem {
                    Label("Profil", systemImage: "person.crop.circle")
                }
                .tag(4)
        }
        .toolbarBackground(JTColors.appBackground, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }
}

#Preview {
    MainTabView()
}
