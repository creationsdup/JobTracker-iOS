import SwiftUI

struct NewApplicationView: View {
    @State private var viewModel: NewApplicationViewModel
    @Environment(\.dismiss) private var dismiss
    var onSaved: ((JobApplication) -> Void)?

    init(application: JobApplication? = nil, onSaved: ((JobApplication) -> Void)? = nil) {
        _viewModel = State(initialValue: NewApplicationViewModel(application: application))
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: JTSpacing.l) {
                        header

                        if !viewModel.isEditing {
                            modeToggle
                        }

                        if viewModel.isEditing || viewModel.formMode == .manual || viewModel.hasFilledForm {
                            applicationForm
                        } else {
                            aiImportCard
                        }

                        if let errorMessage = viewModel.errorMessage {
                            errorCard(errorMessage)
                        }
                    }
                    .padding(.horizontal, JTLayout.screenHorizontalPadding)
                    .padding(.top, JTSpacing.m)
                    .padding(.bottom, JTSpacing.m)
                }
                .scrollIndicators(.hidden)

                if viewModel.isEditing || viewModel.formMode == .manual || viewModel.hasFilledForm {
                    footerButtons
                }
            }
            .background(JTAppBackground())
            .navigationTitle(viewModel.isEditing ? "Modifier" : "Ajouter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundStyle(JTColors.primaryNavy)
                    .accessibilityLabel("Fermer")
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(viewModel.isEditing ? "Modifier la candidature" : "Nouvelle candidature")
                .font(JTTypography.pageTitle)
                .foregroundStyle(JTColors.textPrimary)
            Text(viewModel.isEditing ? "Mets à jour la fiche de cette candidature." : "Renseigne la fiche complète en une seule fois.")
                .font(JTTypography.caption)
                .foregroundStyle(JTColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - IA / Manuelle toggle

    private var modeToggle: some View {
        HStack(spacing: 4) {
            modeButton(title: "✨ IA", isActive: viewModel.formMode == .ai) {
                viewModel.formMode = .ai
                viewModel.resetAIToIdle()
            }
            modeButton(title: "Manuelle", isActive: viewModel.formMode == .manual) {
                viewModel.formMode = .manual
            }
        }
        .padding(4)
        .background(JTColors.sky.opacity(0.25), in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
    }

    private func modeButton(title: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(JTTypography.cardTitle)
                .frame(maxWidth: .infinity, minHeight: 40)
                .foregroundStyle(isActive ? Color.white : JTColors.textSecondary)
        }
        .background(isActive ? JTColors.primaryNavy : Color.clear, in: RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous))
        .buttonStyle(.jtPressable)
    }

    // MARK: - AI import card

    private var aiImportCard: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            sectionLabel("Lien de l'offre")
            JTGlassCard {
                VStack(spacing: JTSpacing.s) {
                    switch viewModel.aiState {
                    case .idle, .error:
                        pillField(label: "URL DE L'OFFRE", text: $viewModel.aiURLInput, prompt: "https://", keyboardType: .URL)
                        Button {
                            Task { await viewModel.startAIImport() }
                        } label: {
                            Text("Analyser l'offre")
                                .font(JTTypography.cardTitle)
                                .foregroundStyle(Color.white)
                                .frame(maxWidth: .infinity, minHeight: 48)
                        }
                        .background(JTColors.primaryNavy, in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
                        .buttonStyle(.jtPressable)
                        .disabled(viewModel.aiURLInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                        if case .error(let message) = viewModel.aiState {
                            aiErrorBlock(message)
                        }
                    case .loading:
                        VStack(spacing: JTSpacing.s) {
                            ProgressView()
                            Text("Analyse de l'offre en cours…")
                                .font(JTTypography.caption)
                                .foregroundStyle(JTColors.textSecondary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 90)
                    case .result(let analysis):
                        aiResultPreview(analysis)
                    }
                }
            }
        }
    }

    private func aiResultPreview(_ analysis: JobOfferAnalysis) -> some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            Text("✨ SUGGESTION IA")
                .font(JTTypography.eyebrow)
                .foregroundStyle(JTColors.accentCyanDark)
            Text(analysis.company)
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)
            Text(analysis.position)
                .font(JTTypography.body)
                .foregroundStyle(JTColors.textSecondary)

            HStack(spacing: JTSpacing.s) {
                if let location = analysis.location, !location.isEmpty {
                    infoChip("📍 \(location)")
                }
                if let contractType = analysis.contractType, !contractType.isEmpty {
                    infoChip("📄 \(contractType)")
                }
            }

            if let notes = analysis.notes, !notes.isEmpty {
                Text(notes)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.textSecondary)
            }

            HStack(spacing: JTSpacing.s) {
                JTSecondaryButton(title: "Modifier l'URL") {
                    viewModel.resetAIToIdle()
                }
                JTPrimaryButton(title: "Utiliser ces infos") {
                    viewModel.applyAIResult(analysis)
                }
            }
        }
    }

    private func infoChip(_ text: String) -> some View {
        Text(text)
            .font(JTTypography.caption.weight(.semibold))
            .foregroundStyle(JTColors.primaryNavy)
            .padding(.horizontal, JTSpacing.s)
            .padding(.vertical, 6)
            .background(JTColors.sky.opacity(0.25), in: Capsule())
    }

    private func aiErrorBlock(_ message: String) -> some View {
        HStack(alignment: .top, spacing: JTSpacing.s) {
            Image(systemName: "exclamationmark.triangle.fill")
            Text(message)
        }
        .font(JTTypography.caption)
        .foregroundStyle(JTColors.dangerText)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(JTSpacing.s)
        .background(JTColors.danger.opacity(0.1), in: RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous))
    }

    // MARK: - Full form (Manuelle, and IA after a result is applied)

    private var applicationForm: some View {
        VStack(alignment: .leading, spacing: JTSpacing.l) {
            VStack(alignment: .leading, spacing: JTSpacing.s) {
                sectionLabel("Informations principales")
                JTGlassCard {
                    VStack(spacing: JTSpacing.s) {
                        pillField(label: "ENTREPRISE", text: $viewModel.companyName, prompt: "Nom de l'entreprise")
                        pillField(label: "POSTE", text: $viewModel.jobTitle, prompt: "Intitulé du poste")
                        pillField(label: "LIEN DE L'OFFRE", text: $viewModel.offerURL, prompt: "https://", keyboardType: .URL)

                        if !viewModel.isEditing {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("STATUT")
                                    .font(JTTypography.eyebrow)
                                    .foregroundStyle(JTColors.accentCyanDark)
                                Picker("Statut", selection: $viewModel.status) {
                                    ForEach(ApplicationStatus.allCases) { status in
                                        Text(status.displayName).tag(status)
                                    }
                                }
                                .pickerStyle(.menu)
                                .tint(JTColors.textPrimary)
                            }
                            .padding(JTSpacing.s)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(JTColors.sky.opacity(0.18), in: RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous))
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: JTSpacing.s) {
                sectionLabel("Détails")
                JTGlassCard {
                    VStack(spacing: JTSpacing.s) {
                        pillField(label: "LOCALISATION", text: $viewModel.location, prompt: "Ville, remote...")

                        HStack(spacing: JTSpacing.s) {
                            pillField(label: "CONTRAT", text: $viewModel.contractType, prompt: "CDI, alternance...")
                            pillField(label: "SALAIRE", text: $viewModel.salary, prompt: "Fourchette ou montant")
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("PRIORITÉ")
                                .font(JTTypography.eyebrow)
                                .foregroundStyle(JTColors.accentCyanDark)
                            Picker("Priorité", selection: $viewModel.priority) {
                                ForEach(ApplicationPriority.allCases) { priority in
                                    Text(priority.displayName).tag(priority)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: JTSpacing.s) {
                sectionLabel("Suivi")
                JTGlassCard {
                    VStack(alignment: .leading, spacing: JTSpacing.s) {
                        Toggle(
                            "Programmer une relance",
                            isOn: Binding(
                                get: { viewModel.nextFollowUpAt != nil },
                                set: { viewModel.nextFollowUpAt = $0 ? Date() : nil }
                            )
                        )
                        .font(JTTypography.body.weight(.semibold))
                        .tint(JTColors.primaryNavy)

                        if viewModel.nextFollowUpAt != nil {
                            DatePicker(
                                "Date de relance",
                                selection: Binding(
                                    get: { viewModel.nextFollowUpAt ?? Date() },
                                    set: { viewModel.nextFollowUpAt = $0 }
                                ),
                                displayedComponents: .date
                            )
                            .font(JTTypography.body)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("NOTES INTERNES")
                                .font(JTTypography.eyebrow)
                                .foregroundStyle(JTColors.accentCyanDark)
                            TextEditor(text: $viewModel.notes)
                                .frame(minHeight: 98)
                                .scrollContentBackground(.hidden)
                                .scrollIndicators(.hidden)
                        }
                        .padding(JTSpacing.s)
                        .background(JTColors.sky.opacity(0.18), in: RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous))
                    }
                }
            }
        }
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(JTTypography.eyebrow)
            .textCase(.uppercase)
            .foregroundStyle(JTColors.textSecondary)
    }

    private func pillField(label: String, text: Binding<String>, prompt: String, keyboardType: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(JTTypography.eyebrow)
                .foregroundStyle(JTColors.accentCyanDark)
            TextField(prompt, text: text)
                .font(JTTypography.body)
                .foregroundStyle(JTColors.textPrimary)
                .keyboardType(keyboardType)
                .textInputAutocapitalization(keyboardType == .URL ? .never : .sentences)
                .autocorrectionDisabled(keyboardType == .URL)
        }
        .padding(JTSpacing.s)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(JTColors.sky.opacity(0.18), in: RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous))
    }

    private var footerButtons: some View {
        HStack(spacing: JTSpacing.m) {
            Button("Annuler") {
                dismiss()
            }
            .font(JTTypography.body.weight(.semibold))
            .foregroundStyle(JTColors.primaryNavy)
            .frame(minHeight: 44)

            Button {
                Task {
                    if let savedApplication = await viewModel.save() {
                        dismiss()
                        onSaved?(savedApplication)
                    }
                }
            } label: {
                Text(viewModel.isSaving ? "Enregistrement..." : "Enregistrer")
                    .font(JTTypography.body.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .background(JTColors.primaryNavy, in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
            .buttonStyle(.jtPressable)
            .disabled(viewModel.isSaving || !viewModel.canContinueFromStep1)
            .opacity(viewModel.isSaving || !viewModel.canContinueFromStep1 ? 0.55 : 1)
        }
        .padding(.horizontal, JTSpacing.m)
        .padding(.top, 6)
        .padding(.bottom, JTSpacing.s)
        .background(JTColors.appBackground)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(JTColors.borderSoft.opacity(0.8))
                .frame(height: 1)
        }
    }

    private func errorCard(_ message: String) -> some View {
        HStack(spacing: JTSpacing.s) {
            Image(systemName: "exclamationmark.triangle.fill")
            Text(message)
        }
        .font(JTTypography.caption)
        .foregroundStyle(JTColors.dangerText)
        .padding(JTSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(JTColors.danger.opacity(0.1), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

#Preview {
    NewApplicationView()
}
