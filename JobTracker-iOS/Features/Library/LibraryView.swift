import SwiftUI

struct LibraryView: View {
    @State private var viewModel = LibraryViewModel()

    var body: some View {
        NavigationStack {
            JTEmptyState(
                iconName: "books.vertical",
                title: "Bibliothèque vide",
                message: "Importe ton CV ou ajoute une entrée pour commencer."
            )
            .navigationTitle("Bibliothèque")
            .task { await viewModel.load() }
        }
    }
}

#Preview {
    LibraryView()
}
