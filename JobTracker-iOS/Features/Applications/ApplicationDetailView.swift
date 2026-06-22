import SwiftUI

struct ApplicationDetailView: View {
    let application: JobApplication

    @State private var viewModel = ApplicationDetailViewModel()

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: JTSpacing.l) {
                header
                infoCard
                timelineCard
                if let notes = application.notes, !notes.isEmpty {
                    notesCard(notes)
                }
            }
            .padding(JTSpacing.m)
        }
        .background(JTColors.appBackground)
        .navigationTitle(application.companyName)
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load(applicationId: application.id) }
    }

    private var header: some View {
        HStack(spacing: JTSpacing.m) {
            CompanyLogoView(companyName: application.companyName, size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(application.companyName)
                    .font(JTTypography.sectionTitle)
                    .foregroundStyle(JTColors.textPrimary)
                Text(application.jobTitle)
                    .font(JTTypography.body)
                    .foregroundStyle(JTColors.textSecondary)
            }
            Spacer()
        }
    }

    private var infoCard: some View {
        JTGlassCard {
            VStack(alignment: .leading, spacing: JTSpacing.m) {
                infoRow(label: "Statut", value: application.status.displayName)
                infoRow(label: "Priorité", value: application.priority.displayName)
                if let location = application.location, !location.isEmpty {
                    infoRow(label: "Localisation", value: location)
                }
                if let contractType = application.contractType, !contractType.isEmpty {
                    infoRow(label: "Contrat", value: contractType)
                }
                if let salary = application.salary, !salary.isEmpty {
                    infoRow(label: "Salaire", value: salary)
                }
                if let appliedAt = application.appliedAt {
                    infoRow(label: "Candidature envoyée le", value: Self.dateFormatter.string(from: appliedAt))
                }
                if let nextFollowUpAt = application.nextFollowUpAt {
                    infoRow(label: "Prochaine relance", value: Self.dateFormatter.string(from: nextFollowUpAt))
                }
                if let offerURL = application.offerURL, let url = URL(string: offerURL), !offerURL.isEmpty {
                    Link(destination: url) {
                        Label("Voir l'offre", systemImage: "link")
                            .font(JTTypography.body)
                            .foregroundStyle(JTColors.accentCyan)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var timelineCard: some View {
        if !viewModel.steps.isEmpty {
            VStack(alignment: .leading, spacing: JTSpacing.s) {
                Text("Timeline")
                    .font(JTTypography.sectionTitle)
                    .foregroundStyle(JTColors.textPrimary)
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

    private func timelineRow(_ step: TimelineStep, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: JTSpacing.m) {
            VStack(spacing: 0) {
                Circle()
                    .fill(timelineColor(for: step.status))
                    .frame(width: 10, height: 10)
                if !isLast {
                    Rectangle()
                        .fill(JTColors.borderSoft)
                        .frame(width: 2)
                }
            }
            .frame(width: 10)
            .padding(.top, 4)

            VStack(alignment: .leading, spacing: 2) {
                Text(step.title)
                    .font(JTTypography.body)
                    .foregroundStyle(JTColors.textPrimary)
                Text(timelineDateText(step))
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.textSecondary)
                if let notes = step.notes, !notes.isEmpty {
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
        case .inProgress: JTColors.accentCyan
        case .upcoming: JTColors.textSecondary
        case .cancelled: JTColors.danger
        }
    }

    private func timelineDateText(_ step: TimelineStep) -> String {
        let dateText = Self.dateFormatter.string(from: step.date)
        guard let time = step.time, !time.isEmpty else { return dateText }
        return "\(dateText) · \(time)"
    }

    private func notesCard(_ notes: String) -> some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            Text("Notes")
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)
            JTGlassCard {
                Text(notes)
                    .font(JTTypography.body)
                    .foregroundStyle(JTColors.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(JTTypography.body)
                .foregroundStyle(JTColors.textSecondary)
            Spacer()
            Text(value)
                .font(JTTypography.body)
                .foregroundStyle(JTColors.textPrimary)
                .multilineTextAlignment(.trailing)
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
