import SwiftUI

struct NewApplicationView: View {
    @State private var viewModel: NewApplicationViewModel
    @Environment(\.dismiss) private var dismiss
    var onSaved: ((JobApplication) -> Void)?

    private static let stepTitles = ["Infos", "Détails", "Notes"]

    init(application: JobApplication? = nil, onSaved: ((JobApplication) -> Void)? = nil) {
        _viewModel = State(initialValue: NewApplicationViewModel(application: application))
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: JTLayout.sectionSpacing) {
                        header
                        stepIndicator
                        currentStep

                        if let errorMessage = viewModel.errorMessage {
                            errorCard(errorMessage)
                        }
                    }
                    .padding(.horizontal, JTLayout.screenHorizontalPadding)
                    .padding(.top, JTLayout.screenTopPadding)
                    .padding(.bottom, JTLayout.contentBottomClearance)
                }

                footerButtons
            }
            .background(JTAppBackground())
            .navigationTitle(viewModel.isEditing ? "Modifier" : "Ajouter")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var header: some View {
        JTPageHeader(
            title: viewModel.isEditing ? "Modifier la candidature" : "Nouvelle candidature",
            subtitle: "Complète l’essentiel maintenant, le reste peut évoluer après chaque échange."
        )
    }

    private var stepIndicator: some View {
        HStack(spacing: JTSpacing.s) {
            ForEach(Self.stepTitles.indices, id: \.self) { index in
                VStack(spacing: JTSpacing.s) {
                    Capsule()
                        .fill(index <= viewModel.step ? JTColors.primaryGradient : LinearGradient(colors: [JTColors.borderSoft], startPoint: .leading, endPoint: .trailing))
                        .frame(height: 5)
                    Text(Self.stepTitles[index])
                        .font(JTTypography.caption)
                        .foregroundStyle(index == viewModel.step ? JTColors.textPrimary : JTColors.textSecondary)
                }
            }
        }
    }

    @ViewBuilder
    private var currentStep: some View {
        switch viewModel.step {
        case 0: stepOne
        case 1: stepTwo
        default: stepThree
        }
    }

    private var stepOne: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Informations principales")
            JTGlassCard {
                VStack(spacing: JTSpacing.m) {
                    field("Entreprise", text: $viewModel.companyName, iconName: "building.2.fill")
                    field("Poste", text: $viewModel.jobTitle, iconName: "briefcase.fill")
                    field("Lien de l'offre", text: $viewModel.offerURL, iconName: "link")
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    menuPicker(title: "Statut", iconName: "tag.fill") {
                        Picker("Statut", selection: $viewModel.status) {
                            ForEach(ApplicationStatus.allCases) { status in
                                Text(status.displayName).tag(status)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }
            }
        }
    }

    private var stepTwo: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Détails")
            JTGlassCard {
                VStack(spacing: JTSpacing.m) {
                    field("Localisation", text: $viewModel.location, iconName: "mappin.and.ellipse")
                    field("Type de contrat", text: $viewModel.contractType, iconName: "doc.text.fill")
                    field("Salaire", text: $viewModel.salary, iconName: "eurosign.circle.fill")

                    VStack(alignment: .leading, spacing: JTSpacing.s) {
                        Label("Priorité", systemImage: "flag.fill")
                            .font(JTTypography.caption)
                            .foregroundStyle(JTColors.textSecondary)
                        Picker("Priorité", selection: $viewModel.priority) {
                            ForEach(ApplicationPriority.allCases) { priority in
                                Text(priority.displayName).tag(priority)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    Toggle(
                        "Programmer une relance",
                        isOn: Binding(
                            get: { viewModel.nextFollowUpAt != nil },
                            set: { viewModel.nextFollowUpAt = $0 ? Date() : nil }
                        )
                    )
                    .tint(JTColors.accentCyanDark)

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
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Notes")
            JTGlassCard {
                VStack(alignment: .leading, spacing: JTSpacing.s) {
                    Label("Notes internes", systemImage: "note.text")
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                    TextEditor(text: $viewModel.notes)
                        .frame(minHeight: 180)
                        .scrollContentBackground(.hidden)
                        .padding(JTSpacing.s)
                        .background(Color.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
        }
    }

    private var footerButtons: some View {
        HStack(spacing: JTSpacing.m) {
            if viewModel.step > 0 {
                Button {
                    withAnimation(.snappy(duration: 0.2)) { viewModel.step -= 1 }
                } label: {
                    Text("Retour")
                        .font(JTTypography.body.weight(.semibold))
                        .foregroundStyle(JTColors.accentCyanDark)
                        .frame(minHeight: 52)
                }
            }

            Spacer()

            if viewModel.step < 2 {
                JTPrimaryButton(title: "Suivant") {
                    withAnimation(.snappy(duration: 0.2)) { viewModel.step += 1 }
                }
                .frame(width: 150)
                .disabled(viewModel.step == 0 && !viewModel.canContinueFromStep1)
                .opacity(viewModel.step == 0 && !viewModel.canContinueFromStep1 ? 0.55 : 1)
            } else {
                JTPrimaryButton(title: viewModel.isSaving ? "Enregistrement…" : "Enregistrer") {
                    Task {
                        if let savedApplication = await viewModel.save() {
                            if viewModel.isEditing {
                                dismiss()
                            } else {
                                viewModel.reset()
                            }
                            onSaved?(savedApplication)
                        }
                    }
                }
                .frame(width: 170)
                .disabled(viewModel.isSaving)
                .opacity(viewModel.isSaving ? 0.65 : 1)
            }
        }
        .padding(.horizontal, JTSpacing.m)
        .padding(.top, JTSpacing.s)
        .padding(.bottom, JTSpacing.m)
        .background(.ultraThinMaterial)
    }

    private func field(_ placeholder: String, text: Binding<String>, iconName: String) -> some View {
        HStack(spacing: JTSpacing.s) {
            Image(systemName: iconName)
                .foregroundStyle(JTColors.textSecondary)
                .frame(width: 22)
            TextField(placeholder, text: text)
                .font(JTTypography.body)
                .foregroundStyle(JTColors.textPrimary)
        }
        .padding(.horizontal, JTSpacing.m)
        .frame(minHeight: 50)
        .background(Color.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(JTColors.borderSoft.opacity(0.7), lineWidth: 1)
        )
    }

    private func menuPicker<Content: View>(title: String, iconName: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: JTSpacing.s) {
            Image(systemName: iconName)
                .foregroundStyle(JTColors.textSecondary)
                .frame(width: 22)
            content()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, JTSpacing.m)
        .frame(minHeight: 50)
        .background(Color.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(JTColors.borderSoft.opacity(0.7), lineWidth: 1)
        )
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
