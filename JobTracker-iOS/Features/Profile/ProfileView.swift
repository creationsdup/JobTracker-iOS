import SwiftUI

struct ProfileView: View {
    @State private var viewModel = ProfileViewModel()

    var body: some View {
        NavigationStack {
            JTEmptyState(
                iconName: "person.crop.circle",
                title: "Profil",
                message: "Tes informations de compte arrivent bientôt."
            )
            .navigationTitle("Profil")
            .task { await viewModel.load() }
        }
    }
}

#Preview {
    ProfileView()
}
