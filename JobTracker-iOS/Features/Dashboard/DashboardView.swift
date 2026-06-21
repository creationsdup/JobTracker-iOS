import SwiftUI

struct DashboardView: View {
    @State private var viewModel = DashboardViewModel()

    var body: some View {
        NavigationStack {
            JTEmptyState(
                iconName: "house",
                title: "Bonjour Maël 👋",
                message: "Ton tableau de bord arrive bientôt."
            )
            .navigationTitle("Accueil")
            .task { await viewModel.load() }
        }
    }
}

#Preview {
    DashboardView()
}
