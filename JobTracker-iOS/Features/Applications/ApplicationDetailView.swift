import SwiftUI

struct ApplicationDetailView: View {
    @State private var application: JobApplication

    @State private var viewModel = ApplicationDetailViewModel()
    @State private var isEditing = false
    @State private var timelineDraft: TimelineStepDraft?
    @State private var isShowingTimelineShortcuts = false
    var onApplicationChanged: ((JobApplication) -> Void)?

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    init(application: JobApplication, onApplicationChanged: ((JobApplication) -> Void)? = nil) {
        _application = State(initialValue: application)
        self.onApplicationChanged = onApplicationChanged
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: JTLayout.sectionSpacing) {
                header
                infoSection
                timelineCard
                notesSection
            }
            .padding(.horizontal, JTLayout.screenHorizontalPadding)
            .padding(.top, JTLayout.screenTopPadding)
            .padding(.bottom, JTSpacing.xl)
        }
        .background(JTAppBackground())
        .navigationTitle(application.companyName)
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load(applicationId: application.id) }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isEditing = true
                } label: {
                    Image(systemName: "pencil")
                }
                .accessibilityLabel("Modifier la candidature")
            }
        }
        .fullScreenCover(isPresented: $isEditing) {
            NewApplicationView(application: application) { savedApplication in
                application = savedApplication
                onApplicationChanged?(savedApplication)
            }
        }
        .sheet(item: $timelineDraft) { draft in
            TimelineStepEditorView(
                draft: draft,
                isSaving: viewModel.isSavingStep
            ) { savedStep in
                Task {
                    if await viewModel.saveStep(savedStep) {
                        timelineDraft = nil
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $isShowingTimelineShortcuts) {
            TimelineShortcutPickerView { shortcut in
                isShowingTimelineShortcuts = false
                addTimelineShortcut(shortcut)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: JTSpacing.m) {
            CompanyLogoView(companyName: application.companyName, size: 44)

            VStack(alignment: .leading, spacing: JTSpacing.s) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(application.companyName)
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.textPrimary)
                    Text(application.jobTitle)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                HStack(spacing: JTSpacing.s) {
                    JTStatusBadge(status: application.status)
                    priorityBadge
                }
            }
            Spacer(minLength: 0)
        }
    }

    private var priorityBadge: some View {
        Text(application.priority.displayName)
            .font(JTTypography.caption.weight(.semibold))
            .foregroundStyle(JTColors.textPrimary)
            .padding(.horizontal, JTSpacing.s)
            .padding(.vertical, 5)
            .background(priorityTint, in: Capsule())
    }

    private var priorityTint: Color {
        JTColors.priorityTint(application.priority)
    }

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: JTSpacing.m) {
            JTSectionHeader(title: "Informations")
            VStack(spacing: JTSpacing.m) {
                infoRow(iconName: "calendar", label: "Date d'envoi", value: application.appliedAt.map(Self.dateFormatter.string) ?? "Non envoyée")
                infoRow(iconName: "mappin.and.ellipse", label: "Localisation", value: clean(application.location) ?? "Non renseignée")
                infoRow(iconName: "doc.text", label: "Contrat", value: clean(application.contractType) ?? "Non renseigné")
                infoRow(iconName: "eurosign.circle", label: "Salaire", value: clean(application.salary) ?? "Non renseigné")

                if let nextFollowUpAt = application.nextFollowUpAt {
                    infoRow(iconName: "bell", label: "Prochaine relance", value: Self.dateFormatter.string(from: nextFollowUpAt))
                }

                if let offerURL = application.offerURL, let url = URL(string: offerURL), !offerURL.isEmpty {
                    Link(destination: url) {
                        HStack(spacing: JTSpacing.s) {
                            Image(systemName: "link")
                                .foregroundStyle(JTColors.accentCyanDark)
                                .frame(width: 18)
                            Text("Voir l'offre")
                                .font(JTTypography.caption.weight(.medium))
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption2.weight(.semibold))
                        }
                        .foregroundStyle(JTColors.accentCyanDark)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var timelineCard: some View {
        VStack(alignment: .leading, spacing: JTSpacing.m) {
            timelineHeader

            if let errorMessage = viewModel.errorMessage {
                timelineErrorBanner(errorMessage)
            }

            switch viewModel.state {
            case .loading:
                HStack(spacing: JTSpacing.s) {
                    ProgressView()
                    Text("Chargement de la timeline…")
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            case .error(let message):
                timelineLoadError(message)
            case .loaded:
                if viewModel.steps.isEmpty {
                    Text("Aucune étape enregistrée pour le moment.")
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(viewModel.steps.enumerated()), id: \.element.id) { index, step in
                            timelineRow(step, isLast: index == viewModel.steps.count - 1)
                        }
                    }
                }
            }
        }
    }

    private func timelineLoadError(_ message: String) -> some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            Text(message)
                .font(JTTypography.caption)
                .foregroundStyle(JTColors.dangerText)
            Button("Réessayer") {
                Task { await viewModel.load(applicationId: application.id) }
            }
            .font(JTTypography.caption.weight(.semibold))
            .foregroundStyle(JTColors.accentCyanDark)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func timelineErrorBanner(_ message: String) -> some View {
        HStack(alignment: .top, spacing: JTSpacing.s) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(JTColors.dangerText)
            Text(message)
                .font(JTTypography.caption)
                .foregroundStyle(JTColors.dangerText)
            Spacer(minLength: 0)
            Button {
                viewModel.errorMessage = nil
            } label: {
                Image(systemName: "xmark")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(JTColors.dangerText)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Masquer l'erreur")
        }
        .padding(JTSpacing.s)
        .background(JTColors.danger.opacity(0.08), in: RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous))
    }

    private var timelineHeader: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            HStack(spacing: JTSpacing.s) {
                Text("Timeline")
                    .font(JTTypography.cardTitle)
                    .foregroundStyle(JTColors.textPrimary)

                Text("\(viewModel.steps.count) étape\(viewModel.steps.count > 1 ? "s" : "")")
                    .font(JTTypography.caption.weight(.semibold))
                    .foregroundStyle(JTColors.textSecondary)
                    .padding(.horizontal, JTSpacing.s)
                    .padding(.vertical, 6)
                    .background(Color.clear, in: Capsule())
                    .overlay(Capsule().strokeBorder(JTColors.borderSoft, lineWidth: 1))

                Spacer(minLength: 0)
            }

            HStack(spacing: JTSpacing.s) {
                Button {
                    timelineDraft = TimelineStepDraft(
                        applicationId: application.id,
                        title: "Relance",
                        status: .upcoming,
                        order: viewModel.nextStepOrder()
                    )
                } label: {
                    Label("Relancer", systemImage: "paperplane")
                        .font(JTTypography.caption.weight(.semibold))
                        .foregroundStyle(JTColors.textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                        .overlay(
                            RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous)
                                .strokeBorder(JTColors.borderSoft, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)

                Button {
                    isShowingTimelineShortcuts = true
                } label: {
                    Label("Ajouter", systemImage: "plus")
                        .font(JTTypography.caption.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                        .background(JTColors.primaryNavy, in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func addTimelineShortcut(_ shortcut: TimelineShortcut) {
        // A custom step opens the editor (UI concern); presets are saved by the view model.
        if shortcut == .custom {
            timelineDraft = TimelineStepDraft(
                applicationId: application.id,
                title: shortcut.title,
                status: shortcut.stepStatus,
                order: viewModel.nextStepOrder()
            )
            return
        }

        Task {
            if let updated = await viewModel.addShortcut(shortcut, to: application) {
                application = updated
                onApplicationChanged?(updated)
            }
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Notes")
            Text(clean(application.notes) ?? "Aucune note pour le moment.")
                .font(JTTypography.caption)
                .foregroundStyle(clean(application.notes) == nil ? JTColors.textSecondary : JTColors.textPrimary)
                .lineSpacing(3)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func timelineRow(_ step: TimelineStep, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: JTSpacing.m) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(timelineColor(for: step.status).opacity(0.14))
                    Circle()
                        .strokeBorder(timelineColor(for: step.status), lineWidth: 2)
                    Image(systemName: timelineIcon(for: step.status))
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(timelineColor(for: step.status))
                }
                .frame(width: 24, height: 24)

                if !isLast {
                    Rectangle()
                        .fill(JTColors.borderSoft)
                        .frame(width: 2, height: 58)
                }
            }
            .frame(width: 24)

            HStack(alignment: .top, spacing: JTSpacing.s) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(step.title)
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.textPrimary)
                    Text(timelineDateText(step))
                        .font(.caption2)
                        .foregroundStyle(JTColors.textSecondary)
                    if let notes = clean(step.notes) {
                        Text(notes)
                            .font(.caption2)
                            .foregroundStyle(JTColors.textSecondary)
                    }
                }

                Spacer(minLength: JTSpacing.s)

                Button {
                    timelineDraft = TimelineStepDraft(step: step)
                } label: {
                    Image(systemName: "pencil")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(JTColors.textSecondary)
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Modifier l'étape")

                Button(role: .destructive) {
                    Task { await viewModel.deleteStep(step) }
                } label: {
                    Image(systemName: "trash")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(JTColors.danger)
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Supprimer l'étape")
            }
            .padding(.bottom, isLast ? 0 : JTSpacing.m)
        }
    }

    private func timelineColor(for status: StepStatus) -> Color {
        switch status {
        case .completed: JTColors.success
        case .inProgress: JTColors.accentCyanDark
        case .upcoming: JTColors.warning
        case .cancelled: JTColors.danger
        }
    }

    private func timelineIcon(for status: StepStatus) -> String {
        switch status {
        case .completed: "checkmark"
        case .inProgress: "clock"
        case .upcoming: "calendar"
        case .cancelled: "xmark"
        }
    }

    private func timelineDateText(_ step: TimelineStep) -> String {
        let dateText = Self.dateFormatter.string(from: step.date)
        guard let time = step.time, !time.isEmpty else { return dateText }
        return "\(dateText) · \(time)"
    }

    private func infoRow(iconName: String, label: String, value: String) -> some View {
        HStack(alignment: .top, spacing: JTSpacing.m) {
            Image(systemName: iconName)
                .foregroundStyle(JTColors.accentCyanDark)
                .frame(width: 18)
            Text(label)
                .font(JTTypography.caption)
                .foregroundStyle(JTColors.textSecondary)
            Spacer(minLength: JTSpacing.m)
            Text(value)
                .font(JTTypography.caption.weight(.medium))
                .foregroundStyle(JTColors.textPrimary)
                .multilineTextAlignment(.trailing)
        }
    }

    private func clean(_ value: String?) -> String? {
        guard let value else { return nil }
        let cleaned = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? nil : cleaned
    }
}

#Preview {
    NavigationStack {
        ApplicationDetailView(
            application: JobApplication(
                id: UUID(),
                userId: UUID(),
                companyName: "SNCF Voyageurs",
                jobTitle: "Chargé de gouvernance de projets innovants",
                status: .interview,
                priority: .high,
                location: "Paris",
                contractType: "CDI",
                salary: "42k€",
                offerURL: "https://www.sncf.com",
                appliedAt: Date(),
                nextFollowUpAt: Date(),
                notes: "Premier entretien très positif.",
                createdAt: Date(),
                updatedAt: Date()
            )
        )
    }
}
