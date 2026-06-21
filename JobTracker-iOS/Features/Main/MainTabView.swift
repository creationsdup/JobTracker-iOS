import SwiftUI

struct MainTabView: View {
    @State private var isShowingNewApplication = false

    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Accueil", systemImage: "house")
                }

            ApplicationsListView()
                .tabItem {
                    Label("Candidatures", systemImage: "list.bullet.rectangle")
                }

            Color.clear
                .onAppear { isShowingNewApplication = true }
                .tabItem {
                    Label("Ajouter", systemImage: "plus.circle.fill")
                }

            LibraryView()
                .tabItem {
                    Label("Bibliothèque", systemImage: "books.vertical")
                }

            ProfileView()
                .tabItem {
                    Label("Profil", systemImage: "person.crop.circle")
                }
        }
        .sheet(isPresented: $isShowingNewApplication) {
            NewApplicationView()
        }
    }
}

#Preview {
    MainTabView()
}
