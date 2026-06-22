import SwiftUI

struct NewApplicationView: View {
    @State private var viewModel = NewApplicationViewModel()
    var onSaved: (() -> Void)?

    private static let stepTitles = ["Informations", "Détails", "Notes"]

    var body: some View {
        NavigationStack {
            VStack(spacing: JTSpacing.m) {
                stepIndicator

                ScrollView {
                    VStack(alignment: .leading, spacing: JTSpacing.m) {
                        switch viewModel.step {
                        case 0: stepOne
                        case 1: stepTwo
                        default: stepThree
                        }

                        if let errorMessage = viewModel.errorMessage {
                            Text(errorMessage)
                                .font(JTTypography.caption)
                                .foregroundStyle(JTColors.danger)
                        }
                    }
                    .padding(JTSpacing.m)
                }

                footerButtons
                    .padding(.horizontal, JTSpacing.m)
                    .padding(.bottom, JTSpacing.m)
            }
            .background(JTColors.appBackground)
            .navigationTitle("Nouvelle candidature")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .tabBar)
        }
    }

    private var stepIndicator: some View {
        HStack(spacing: JTSpacing.s) {
            ForEach(Self.stepTitles.indices, id: \.self) { index in
                Capsule()
                    .fill(index <= viewModel.step ? JTColors.accentCyan : JTColors.chipBackground)
                    .frame(height: 4)
            }
        }
        .padding(.horizontal, JTSpacing.m)
        .padding(.top, JTSpacing.s)
    }

    private var stepOne: some View {
        VStack(alignment: .leading, spacing: JTSpacing.m) {
            Text("Informations principales")
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)

            JTGlassCard {
                VStack(spacing: JTSpacing.m) {
                    TextField("Entreprise", text: $viewModel.companyName)
                    TextField("Poste", text: $viewModel.jobTitle)
                    TextField("Lien de l'offre", text: $viewModel.offerURL)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    Picker("Statut", selection: $viewModel.status) {
                        ForEach(ApplicationStatus.allCases) { status in
                            Text(status.displayName).tag(status)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private var stepTwo: some View {
        VStack(alignment: .leading, spacing: JTSpacing.m) {
            Text("Détails")
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)

            JTGlassCard {
                VStack(spacing: JTSpacing.m) {
                    TextField("Localisation", text: $viewModel.location)
                    TextField("Type de contrat", text: $viewModel.contractType)

                    Picker("Priorité", selection: $viewModel.priority) {
                        ForEach(ApplicationPriority.allCases) { priority in
                            Text(priority.displayName).tag(priority)
                        }
                    }
                    .pickerStyle(.segmented)

                    Toggle(
                        "Programmer une relance",
                        isOn: Binding(
                            get: { viewModel.nextFollowUpAt != nil },
                            set: { viewModel.nextFollowUpAt = $0 ? Date() : nil }
                        )
                    )

                    if viewModel.nextFollowUpAt != nil {
                        DatePicker(
                            "Date de relance",
                            selection: Binding(
                                get: { viewModel.nextFollowUpAt ?? Date() },
                                set: { viewModel.nextFollowUpAt = $0 }
                            ),
                            displayedComponents: .date
                        )
                    }
                }
            }
        }
    }

    private var stepThree: some View {
        VStack(alignment: .leading, spacing: JTSpacing.m) {
            Text("Notes")
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)

            JTGlassCard {
                TextEditor(text: $viewModel.notes)
                    .frame(minHeight: 160)
            }
        }
    }

    @ViewBuilder
    private var footerButtons: some View {
        HStack(spacing: JTSpacing.m) {
            if viewModel.step > 0 {
                Button("Retour") { viewModel.step -= 1 }
                    .font(JTTypography.body)
                    .foregroundStyle(JTColors.accentCyan)
            }

            Spacer()

            if viewModel.step < 2 {
                JTPrimaryButton(title: "Suivant") { viewModel.step += 1 }
                    .frame(width: 140)
                    .disabled(viewModel.step == 0 && !viewModel.canContinueFromStep1)
                    .opacity(viewModel.step == 0 && !viewModel.canContinueFromStep1 ? 0.5 : 1)
            } else {
                JTPrimaryButton(title: viewModel.isSaving ? "Enregistrement…" : "Enregistrer") {
                    Task {
                        if await viewModel.save() {
                            viewModel.reset()
                            onSaved?()
                        }
                    }
                }
                .frame(width: 160)
                .disabled(viewModel.isSaving)
            }
        }
    }
}

#Preview {
    NewApplicationView()
}
