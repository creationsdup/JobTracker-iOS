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
                    VStack(alignment: .leading, spacing: JTSpacing.m) {
                        header
                        applicationForm

                        if let errorMessage = viewModel.errorMessage {
                            errorCard(errorMessage)
                        }
                    }
                    .padding(.horizontal, JTLayout.screenHorizontalPadding)
                    .padding(.top, JTSpacing.m)
                    .padding(.bottom, JTSpacing.m)
                }
                .scrollIndicators(.hidden)

                footerButtons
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
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)
            Text("Renseigne la fiche complète en une seule fois.")
                .font(.caption2)
                .foregroundStyle(JTColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(JTSpacing.s)
        .background(JTColors.primaryNavy.opacity(0.05), in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous)
                .strokeBorder(JTColors.primaryNavy.opacity(0.14), lineWidth: 1)
        )
    }

    private var applicationForm: some View {
        formGroup {
            VStack(spacing: JTSpacing.s) {
                field("Entreprise", text: $viewModel.companyName, iconName: "building.2.fill", prompt: "Nom de l'entreprise")
                field("Poste", text: $viewModel.jobTitle, iconName: "briefcase.fill", prompt: "Intitulé du poste")
                field("Lien de l'offre", text: $viewModel.offerURL, iconName: "link", prompt: "https://")
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                if !viewModel.isEditing {
                    menuPicker(title: "Statut", iconName: "tag.fill") {
                        Picker("Statut", selection: $viewModel.status) {
                            ForEach(ApplicationStatus.allCases) { status in
                                Text(status.displayName).tag(status)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }

                field("Localisation", text: $viewModel.location, iconName: "mappin.and.ellipse", prompt: "Ville, remote...")
                field("Type de contrat", text: $viewModel.contractType, iconName: "doc.text.fill", prompt: "CDI, alternance...")
                field("Salaire", text: $viewModel.salary, iconName: "eurosign.circle.fill", prompt: "Fourchette ou montant")

                VStack(alignment: .leading, spacing: 6) {
                    Label("Priorité", systemImage: "flag.fill")
                        .font(JTTypography.caption.weight(.semibold))
                        .foregroundStyle(JTColors.textSecondary)
                    Picker("Priorité", selection: $viewModel.priority) {
                        ForEach(ApplicationPriority.allCases) { priority in
                            Text(priority.displayName).tag(priority)
                        }
                }
                .pickerStyle(.segmented)
                .tint(JTColors.primaryNavy)
                .font(JTTypography.caption)
                }

                Toggle(
                    "Programmer une relance",
                    isOn: Binding(
                        get: { viewModel.nextFollowUpAt != nil },
                        set: { viewModel.nextFollowUpAt = $0 ? Date() : nil }
                    )
                )
                .tint(JTColors.primaryNavy)
                .font(.caption.weight(.semibold))

                if viewModel.nextFollowUpAt != nil {
                    DatePicker(
                        "Date de relance",
                        selection: Binding(
                            get: { viewModel.nextFollowUpAt ?? Date() },
                            set: { viewModel.nextFollowUpAt = $0 }
                        ),
                        displayedComponents: .date
                    )
                    .font(.caption)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Label("Notes internes", systemImage: "note.text")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(JTColors.textSecondary)
                    TextEditor(text: $viewModel.notes)
                        .frame(minHeight: 98)
                        .scrollContentBackground(.hidden)
                        .scrollIndicators(.hidden)
                        .padding(JTSpacing.s)
                        .background(JTColors.primaryNavy.opacity(0.04), in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous)
                                .strokeBorder(JTColors.borderSoft.opacity(0.8), lineWidth: 1)
                        )
                }
            }
        }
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

    private func formGroup<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(JTSpacing.s)
            .background(Color.white, in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous)
                    .strokeBorder(JTColors.primaryNavy.opacity(0.12), lineWidth: 1)
            )
    }

    private func field(_ title: String, text: Binding<String>, iconName: String, prompt: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Label(title, systemImage: iconName)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(JTColors.textSecondary)

            HStack(spacing: JTSpacing.s) {
                Image(systemName: iconName)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(JTColors.primaryNavy)
                    .frame(width: 22, height: 22)
                    .background(JTColors.primaryNavy.opacity(0.08), in: RoundedRectangle(cornerRadius: 7, style: .continuous))

                TextField(prompt, text: text)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.textPrimary)
            }
            .padding(.horizontal, JTSpacing.s)
            .frame(minHeight: 38)
            .background(JTColors.primaryNavy.opacity(0.04), in: RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous)
                    .strokeBorder(JTColors.borderSoft.opacity(0.8), lineWidth: 1)
            )
        }
    }

    private func menuPicker<Content: View>(title: String, iconName: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Label(title, systemImage: iconName)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(JTColors.textSecondary)

            HStack(spacing: JTSpacing.s) {
                Image(systemName: iconName)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(JTColors.primaryNavy)
                    .frame(width: 22, height: 22)
                    .background(JTColors.primaryNavy.opacity(0.08), in: RoundedRectangle(cornerRadius: 7, style: .continuous))

                content()
                    .font(JTTypography.caption)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, JTSpacing.s)
            .frame(minHeight: 38)
            .background(JTColors.primaryNavy.opacity(0.04), in: RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous)
                    .strokeBorder(JTColors.borderSoft.opacity(0.8), lineWidth: 1)
            )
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
