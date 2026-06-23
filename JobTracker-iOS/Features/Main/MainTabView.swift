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

            ApplicationsListView()
                .tabItem {
                    Label("Candidatures", systemImage: "briefcase")
                }
                .tag(1)

            NewApplicationView(onSaved: { _ in selectedTab = 1 })
                .tabItem {
                    Label("Ajouter", systemImage: "plus.circle")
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
    }
}

#Preview {
    MainTabView()
}
