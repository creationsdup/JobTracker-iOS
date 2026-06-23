import SwiftUI

struct DashboardView: View {
    @State private var viewModel = DashboardViewModel()

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    var body: some View {
        NavigationStack {
            content
                .background(JTAppBackground())
                .navigationBarTitleDisplayMode(.inline)
                .onAppear { Task { await viewModel.load() } }
                .refreshable { await viewModel.load(force: true) }
                .animation(.snappy(duration: 0.25), value: viewModel.state)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .tint(JTColors.accentCyanDark)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .error(let message):
            JTEmptyState(
                iconName: "exclamationmark.triangle",
                title: "Impossible de charger le tableau de bord",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await viewModel.load(force: true) } }
            )
            .padding(JTSpacing.m)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded:
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: JTLayout.sectionSpacing) {
                    header
                    kpiGrid
                    statusDistributionCard
                    weeklyGoalCard
                    nextActionCard
                    todaySection
                    recentActivitySection
                }
                .padding(.horizontal, JTLayout.screenHorizontalPadding)
                .padding(.top, JTLayout.screenTopPadding)
                .padding(.bottom, JTLayout.contentBottomClearance)
            }
            .transition(.opacity.combined(with: .move(edge: .bottom)))
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: JTSpacing.xs) {
            JTPageHeader(title: "Bonjour Maël 👋", subtitle: "Voici le suivi de tes candidatures")
            Text(Self.dateFormatter.string(from: Date()).capitalized)
                .font(JTTypography.caption)
                .foregroundStyle(JTColors.textSecondary.opacity(0.85))
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var kpiGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: JTSpacing.m) {
            JTStatTile(title: "Total", value: "\(viewModel.totalCount)", iconName: "folder.fill", tint: JTColors.sky.opacity(0.35))
            JTStatTile(title: "En cours", value: "\(viewModel.inProgressCount)", iconName: "clock.fill", tint: JTColors.statusTint(.applied))
            JTStatTile(title: "Entretiens", value: "\(viewModel.interviewCount)", iconName: "person.2.fill", tint: JTColors.statusTint(.interview))
            JTStatTile(title: "Offres", value: "\(viewModel.offerCount)", iconName: "sparkles", tint: JTColors.statusTint(.offer))
        }
    }

    private var statusSegments: [JTDonutSegment] {
        let counts = Dictionary(uniqueKeysWithValues: viewModel.pipelineCounts.map { ($0.status, $0.count) })
        return [
            JTDonutSegment(label: "En cours", value: counts[.applied] ?? 0, color: JTColors.teal),
            JTDonutSegment(label: "Entretiens", value: counts[.interview] ?? 0, color: JTColors.amber),
            JTDonutSegment(label: "Offres", value: counts[.offer] ?? 0, color: JTColors.success),
            JTDonutSegment(label: "Refusées", value: counts[.rejected] ?? 0, color: JTColors.danger)
        ]
    }

    private var statusDistributionCard: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Statistiques")
            JTGlassCard {
                JTDonutChart(segments: statusSegments)
            }
        }
    }

    private var weeklyGoalCard: some View {
        JTGlassCard {
            VStack(alignment: .leading, spacing: JTSpacing.m) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Objectif de la semaine")
                            .font(JTTypography.cardTitle)
                            .foregroundStyle(JTColors.textPrimary)
                        Text("\(viewModel.weeklyApplicationsCount) / \(viewModel.weeklyGoalTarget) candidatures envoyées")
                            .font(JTTypography.caption)
                            .foregroundStyle(JTColors.textSecondary)
                    }
                    Spacer()
                    Text("\(Int((viewModel.weeklyGoalProgress * 100).rounded()))%")
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.accentCyanDark)
                }

                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule().fill(JTColors.sky.opacity(0.35))
                        Capsule()
                            .fill(JTColors.primaryGradient)
                            .frame(width: proxy.size.width * viewModel.weeklyGoalProgress)
                    }
                }
                .frame(height: 12)
            }
        }
    }

    private var nextActionCard: some View {
        JTGlassCard {
            HStack(alignment: .top, spacing: JTSpacing.m) {
                ZStack {
                    Circle().fill(JTColors.amber.opacity(0.18))
                    Image(systemName: "sparkles")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(JTColors.warning)
                }
                .frame(width: 46, height: 46)

                VStack(alignment: .leading, spacing: JTSpacing.xs) {
                    Text("Prochaine action")
                        .font(JTTypography.eyebrow)
                        .textCase(.uppercase)
                        .foregroundStyle(JTColors.textSecondary)
                    Text(viewModel.nextActionTitle)
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.textPrimary)
                    Text(viewModel.nextActionSubtitle)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                }
                Spacer()
            }
        }
    }

    private var todaySection: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "À faire aujourd'hui")
            VStack(spacing: JTSpacing.s) {
                if viewModel.todayActions.isEmpty {
                    todoRow("Garder ton pipeline à jour", iconName: "checkmark.circle")
                } else {
                    ForEach(Array(viewModel.todayActions.enumerated()), id: \.offset) { _, action in
                        todoRow(action, iconName: "checkmark.circle")
                    }
                }
            }
        }
    }

    private func todoRow(_ title: String, iconName: String) -> some View {
        HStack(spacing: JTSpacing.m) {
            Image(systemName: iconName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(JTColors.accentCyanDark)
            Text(title)
                .font(JTTypography.body)
                .foregroundStyle(JTColors.textPrimary)
            Spacer()
        }
        .padding(JTSpacing.m)
        .background(Color.white.opacity(0.74), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.white.opacity(0.86), lineWidth: 1)
        )
    }

    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Candidatures récentes")

            if viewModel.recentApplications.isEmpty {
                JTEmptyState(
                    iconName: "clock",
                    title: "Aucune activité récente",
                    message: "Les dernières candidatures apparaîtront ici."
                )
            } else {
                VStack(spacing: JTSpacing.s) {
                    ForEach(viewModel.recentApplications) { application in
                        JTApplicationCard(application: application)
                    }
                }
            }
        }
    }
}

#Preview {
    DashboardView()
}
