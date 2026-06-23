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
        let draft = TimelineStepDraft(
            applicationId: application.id,
            title: shortcut.title,
            status: shortcut.stepStatus,
            order: viewModel.nextStepOrder()
        )

        if shortcut == .custom {
            timelineDraft = draft
            return
        }

        Task {
            guard await viewModel.saveStep(draft.step) else { return }
            guard let newStatus = shortcut.applicationStatus, application.status != newStatus else { return }
            if let updated = await viewModel.updateStatus(newStatus, for: application) {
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
                        .font(.system(size: 10, weight: .bold))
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
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(JTColors.textSecondary)
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Modifier l'étape")

                Button(role: .destructive) {
                    Task { await viewModel.deleteStep(step) }
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14, weight: .medium))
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

private struct TimelineStepDraft: Identifiable {
    let id: UUID
    let applicationId: UUID
    let createdAt: Date
    var title: String
    var date: Date
    var time: String
    var notes: String
    var status: StepStatus
    var order: Int

    init(applicationId: UUID, title: String, status: StepStatus, order: Int) {
        id = UUID()
        self.applicationId = applicationId
        createdAt = Date()
        self.title = title
        date = Date()
        time = ""
        notes = ""
        self.status = status
        self.order = order
    }

    init(step: TimelineStep) {
        id = step.id
        applicationId = step.applicationId
        createdAt = step.createdAt
        title = step.title
        date = step.date
        time = step.time ?? ""
        notes = step.notes ?? ""
        status = step.status
        order = step.order
    }

    var step: TimelineStep {
        TimelineStep(
            id: id,
            applicationId: applicationId,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            date: date,
            time: clean(time),
            notes: clean(notes),
            status: status,
            order: order,
            createdAt: createdAt
        )
    }

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func clean(_ value: String) -> String? {
        let cleaned = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? nil : cleaned
    }
}

private enum TimelineShortcut: CaseIterable, Identifiable {
    case applicationSent
    case acknowledgement
    case hrInterview
    case managerInterview
    case test
    case offer
    case rejection
    case custom

    var id: Self { self }

    var title: String {
        switch self {
        case .applicationSent: "Candidature envoyée"
        case .acknowledgement: "Accusé de réception"
        case .hrInterview: "Entretien RH"
        case .managerInterview: "Entretien manager"
        case .test: "Test / cas pratique"
        case .offer: "Offre reçue"
        case .rejection: "Refus"
        case .custom: "Étape libre"
        }
    }

    var subtitle: String {
        switch self {
        case .applicationSent: "Statut: Postulée"
        case .acknowledgement: "Statut: Pré-sélection"
        case .hrInterview: "Statut: Entretien"
        case .managerInterview: "Statut: Entretien"
        case .test: "Statut: Test technique"
        case .offer: "Statut: Offre reçue"
        case .rejection: "Statut: Refusée"
        case .custom: "Personnaliser cette étape"
        }
    }

    var emoji: String {
        switch self {
        case .applicationSent: "📤"
        case .acknowledgement: "📩"
        case .hrInterview: "🎙️"
        case .managerInterview: "🧑‍💼"
        case .test: "📋"
        case .offer: "✅"
        case .rejection: "❌"
        case .custom: "✏️"
        }
    }

    var stepStatus: StepStatus {
        switch self {
        case .applicationSent, .acknowledgement, .offer:
            .completed
        case .hrInterview, .managerInterview, .test, .custom:
            .inProgress
        case .rejection:
            .cancelled
        }
    }

    /// The application-level status this shortcut should advance to, if any.
    /// `.acknowledgement` and `.custom` don't map to a distinct `ApplicationStatus`, so they leave it unchanged.
    var applicationStatus: ApplicationStatus? {
        switch self {
        case .applicationSent: .applied
        case .hrInterview, .managerInterview, .test: .interview
        case .offer: .offer
        case .rejection: .rejected
        case .acknowledgement, .custom: nil
        }
    }
}

private struct TimelineShortcutPickerView: View {
    @Environment(\.dismiss) private var dismiss
    let onSelect: (TimelineShortcut) -> Void

    private let columns = [
        GridItem(.flexible(), spacing: JTSpacing.s),
        GridItem(.flexible(), spacing: JTSpacing.s)
    ]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: columns, spacing: JTSpacing.s) {
                    ForEach(TimelineShortcut.allCases) { shortcut in
                        Button {
                            onSelect(shortcut)
                        } label: {
                            VStack(alignment: .leading, spacing: JTSpacing.s) {
                                Text(shortcut.emoji)
                                    .font(.system(size: 26))

                                Spacer(minLength: 0)

                                Text(shortcut.title)
                                    .font(JTTypography.cardTitle)
                                    .foregroundStyle(JTColors.textPrimary)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)

                                Text(shortcut.subtitle)
                                    .font(JTTypography.caption)
                                    .foregroundStyle(JTColors.textSecondary)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .frame(height: 132, alignment: .topLeading)
                            .padding(JTSpacing.m)
                            .background(Color.clear, in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous)
                                    .strokeBorder(JTColors.borderSoft, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(JTSpacing.m)
            }
            .background(JTAppBackground())
            .navigationTitle("Ajouter une étape")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") {
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct TimelineStepEditorView: View {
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
