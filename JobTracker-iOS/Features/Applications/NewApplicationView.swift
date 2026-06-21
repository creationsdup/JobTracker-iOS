import SwiftUI

struct NewApplicationView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            JTEmptyState(
                iconName: "plus.circle",
                title: "Nouvelle candidature",
                message: "Le formulaire d'ajout arrive bientôt."
            )
            .navigationTitle("Nouvelle candidature")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    NewApplicationView()
}
