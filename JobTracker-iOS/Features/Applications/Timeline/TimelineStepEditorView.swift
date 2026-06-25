import SwiftUI

/// A form sheet for creating or editing a single timeline step.
struct TimelineStepEditorView: View {
    @State private var draft: TimelineStepDraft
    @Environment(\.dismiss) private var dismiss

    let isSaving: Bool
    let onSave: (TimelineStep) -> Void

    init(draft: TimelineStepDraft, isSaving: Bool, onSave: @escaping (TimelineStep) -> Void) {
        _draft = State(initialValue: draft)
        self.isSaving = isSaving
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Étape") {
                    TextField("Titre", text: $draft.title)
                    DatePicker("Date", selection: $draft.date, displayedComponents: .date)
                    TextField("Heure", text: $draft.time)
                    Picker("Statut", selection: $draft.status) {
                        ForEach(StepStatus.allCases, id: \.self) { status in
                            Text(label(for: status)).tag(status)
                        }
                    }
                }

                Section("Notes") {
                    TextEditor(text: $draft.notes)
                        .frame(minHeight: 110)
                }
            }
            .scrollIndicators(.hidden)
            .navigationTitle("Étape timeline")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button(isSaving ? "Enregistrement..." : "Enregistrer") {
                        onSave(draft.step)
                    }
                    .disabled(!draft.canSave || isSaving)
                }
            }
        }
    }

    private func label(for status: StepStatus) -> String {
        switch status {
        case .completed: "Terminée"
        case .inProgress: "En cours"
        case .upcoming: "À venir"
        case .cancelled: "Annulée"
        }
    }
}
