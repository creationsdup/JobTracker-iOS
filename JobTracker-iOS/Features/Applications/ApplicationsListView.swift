import SwiftUI

struct ApplicationsListView: View {
    @State private var viewModel = ApplicationsViewModel()

    var body: some View {
        NavigationStack {
            JTEmptyState(
                iconName: "tray",
                title: "Aucune candidature pour le moment",
                message: "Ajoutez votre première candidature pour commencer votre suivi."
            )
            .navigationTitle("Candidatures")
            .task { await viewModel.load() }
        }
    }
}

#Preview {
    ApplicationsListView()
}
