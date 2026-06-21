import SwiftUI

struct ApplicationsListView: View {
    @State private var viewModel = ApplicationsViewModel()

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Candidatures")
                .searchable(text: $viewModel.searchText, prompt: "Rechercher une entreprise, un poste")
                .task { await viewModel.load() }
                .refreshable { await viewModel.load() }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .error(let message):
            JTEmptyState(
                iconName: "exclamationmark.triangle",
                title: "Impossible de charger les candidatures",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await viewModel.load() } }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded:
            loadedContent
        }
    }

    @ViewBuilder
    private var loadedContent: some View {
        VStack(spacing: 0) {
            filterChips

            if viewModel.filteredApplications.isEmpty {
                JTEmptyState(
                    iconName: "tray",
                    title: "Aucune candidature pour le moment",
                    message: "Ajoutez votre première candidature pour commencer votre suivi."
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: JTSpacing.m) {
                        ForEach(viewModel.filteredApplications) { application in
                            ApplicationCard(application: application, dateFormatter: Self.dateFormatter)
                        }
                    }
                    .padding(JTSpacing.m)
                }
            }
        }
        .background(JTColors.background)
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: JTSpacing.s) {
                JTChip(title: "Tout", isSelected: viewModel.selectedFilter == nil) {
                    viewModel.selectedFilter = nil
                }
                ForEach(ApplicationStatus.allCases) { status in
                    JTChip(title: status.displayName, isSelected: viewModel.selectedFilter == status) {
                        viewModel.selectedFilter = status
                    }
                }
            }
            .padding(.horizontal, JTSpacing.m)
            .padding(.vertical, JTSpacing.s)
        }
    }
}

private struct ApplicationCard: View {
    let application: JobApplication
    let dateFormatter: DateFormatter

    var body: some View {
        JTGlassCard {
            VStack(alignment: .leading, spacing: JTSpacing.s) {
                HStack(alignment: .top, spacing: JTSpacing.s) {
                    CompanyLogoView(companyName: application.companyName, size: 40)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(application.companyName)
                            .font(JTTypography.cardTitle)
                            .foregroundStyle(JTColors.textPrimary)
                        Text(application.jobTitle)
                            .font(JTTypography.body)
                            .foregroundStyle(JTColors.textSecondary)
                    }
                    Spacer()
                    statusBadge
                }

                HStack(spacing: JTSpacing.s) {
                    priorityBadge
                    if let location = application.location {
                        Label(location, systemImage: "mappin.and.ellipse")
                            .font(JTTypography.caption)
                            .foregroundStyle(JTColors.textSecondary)
                    }
                }

                if let appliedAt = application.appliedAt {
                    Text("Candidature envoyée le \(dateFormatter.string(from: appliedAt))")
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                }

                if let nextFollowUpAt = application.nextFollowUpAt {
                    Label(
                        "Relance le \(dateFormatter.string(from: nextFollowUpAt))",
                        systemImage: "bell"
                    )
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.warning)
                }
            }
        }
    }

    private var statusBadge: some View {
        Text(application.status.displayName)
            .font(JTTypography.caption)
            .foregroundStyle(JTColors.white)
            .padding(.horizontal, JTSpacing.s)
            .padding(.vertical, 4)
            .background(statusColor, in: Capsule())
    }

    private var statusColor: Color {
        switch application.status {
        case .toApply: JTColors.textSecondary
        case .applied: JTColors.accentBlue
        case .interview: JTColors.warning
        case .offer: JTColors.success
        case .rejected: JTColors.danger
        }
    }

    private var priorityBadge: some View {
        Text(application.priority.displayName)
            .font(JTTypography.caption)
            .foregroundStyle(JTColors.textSecondary)
            .padding(.horizontal, JTSpacing.s)
            .padding(.vertical, 4)
            .background(JTColors.lightBlue, in: Capsule())
    }
}

#Preview {
    ApplicationsListView()
}
