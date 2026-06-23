import SwiftUI

struct ApplicationDetailView: View {
    @State private var application: JobApplication

    @State private var viewModel = ApplicationDetailViewModel()
    @State private var isEditing = false

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    init(application: JobApplication) {
        _application = State(initialValue: application)
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: JTLayout.sectionSpacing) {
                header
                infoCard
                actionCard
                timelineCard
                notesCard
            }
            .padding(.horizontal, JTLayout.screenHorizontalPadding)
            .padding(.top, JTLayout.screenTopPadding)
            .padding(.bottom, JTLayout.contentBottomClearance)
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
                    Label("Modifier", systemImage: "pencil")
                }
            }
        }
        .sheet(isPresented: $isEditing) {
            NewApplicationView(application: application) { savedApplication in
                application = savedApplication
            }
        }
    }

    private var header: some View {
        JTGlassCard {
            HStack(alignment: .top, spacing: JTSpacing.m) {
                CompanyLogoView(companyName: application.companyName, size: 62)
                VStack(alignment: .leading, spacing: JTSpacing.s) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(application.companyName)
                            .font(JTTypography.sectionTitle)
                            .foregroundStyle(JTColors.textPrimary)
                        Text(application.jobTitle)
                            .font(JTTypography.body)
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
        switch application.priority {
        case .low: JTColors.softBlue
        case .medium: JTColors.lavender
        case .high: JTColors.softPeach
        }
    }

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Informations")
            JTGlassCard {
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
                            HStack(spacing: JTSpacing.m) {
                                Image(systemName: "link")
                                    .foregroundStyle(JTColors.accentCyanDark)
                                    .frame(width: 22)
                                Text("Voir l'offre")
                                    .font(JTTypography.body)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.caption.weight(.semibold))
                            }
                            .foregroundStyle(JTColors.accentCyanDark)
                        }
                    }
                }
            }
        }
    }

    private var actionCard: some View {
        JTGlassCard {
            HStack(spacing: JTSpacing.m) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Actions")
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.textPrimary)
                    Text("Garde cette fiche à jour après chaque échange.")
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                }
                Spacer()
                Button {
                    isEditing = true
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(JTColors.textPrimary)
                        .frame(width: 44, height: 44)
                        .background(JTColors.primaryGradient, in: Circle())
                }
                .buttonStyle(.jtPressable)
                .accessibilityLabel("Modifier la candidature")
            }
        }
    }

    @ViewBuilder
    private var timelineCard: some View {
        if !viewModel.steps.isEmpty {
            VStack(alignment: .leading, spacing: JTSpacing.s) {
                JTSectionHeader(title: "Historique")
                JTGlassCard {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(viewModel.steps.enumerated()), id: \.element.id) { index, step in
                            timelineRow(step, isLast: index == viewModel.steps.count - 1)
                        }
                    }
                }
            }
        }
    }

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Notes")
            JTGlassCard {
                Text(clean(application.notes) ?? "Aucune note pour le moment.")
                    .font(JTTypography.body)
                    .foregroundStyle(clean(application.notes) == nil ? JTColors.textSecondary : JTColors.textPrimary)
                    .lineSpacing(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func timelineRow(_ step: TimelineStep, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: JTSpacing.m) {
            VStack(spacing: 0) {
                Circle()
                    .fill(timelineColor(for: step.status))
                    .frame(width: 12, height: 12)
                if !isLast {
                    Rectangle()
                        .fill(JTColors.borderSoft)
                        .frame(width: 2, height: 44)
                }
            }
            .frame(width: 12)
            .padding(.top, 4)

            VStack(alignment: .leading, spacing: 3) {
                Text(step.title)
                    .font(JTTypography.body.weight(.semibold))
                    .foregroundStyle(JTColors.textPrimary)
                Text(timelineDateText(step))
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.textSecondary)
                if let notes = clean(step.notes) {
                    Text(notes)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                }
            }
            .padding(.bottom, isLast ? 0 : JTSpacing.m)
        }
    }

    private func timelineColor(for status: StepStatus) -> Color {
        switch status {
        case .completed: JTColors.success
        case .inProgress: JTColors.accentCyanDark
        case .upcoming: JTColors.peach
        case .cancelled: JTColors.danger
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
                .frame(width: 22)
            Text(label)
                .font(JTTypography.body)
                .foregroundStyle(JTColors.textSecondary)
            Spacer(minLength: JTSpacing.m)
            Text(value)
                .font(JTTypography.body.weight(.medium))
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
