import SwiftUI

struct GoalsView: View {
    @State private var viewModel = GoalsViewModel()

    var body: some View {
        NavigationStack {
            content
                .background(JTAppBackground())
                .navigationBarTitleDisplayMode(.inline)
                .task { await viewModel.load() }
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
                title: "Impossible de charger les objectifs",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await viewModel.load(force: true) } }
            )
            .padding(JTSpacing.m)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded:
            loadedContent
                .transition(.opacity.combined(with: .move(edge: .bottom)))
        }
    }

    private var loadedContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: JTLayout.sectionSpacing) {
                JTPageHeader(title: "Objectifs", subtitle: "Cible et critères de recherche")

                if let activeGoal = viewModel.activeGoal {
                    activeGoalCard(activeGoal)
                }

                VStack(alignment: .leading, spacing: JTSpacing.s) {
                    JTSectionHeader(title: "Tous les objectifs")

                    if viewModel.goals.isEmpty {
                        JTEmptyState(
                            iconName: "target",
                            title: "Aucun objectif",
                            message: "Définis un objectif pour cadrer ta recherche."
                        )
                        .frame(maxWidth: .infinity)
                    } else {
                        LazyVStack(spacing: JTSpacing.m) {
                            ForEach(viewModel.goals) { goal in
                                goalCard(goal)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, JTLayout.screenHorizontalPadding)
            .padding(.top, JTLayout.screenTopPadding)
            .padding(.bottom, JTLayout.contentBottomClearance)
        }
    }

    private func activeGoalCard(_ goal: Goal) -> some View {
        JTGlassCard {
            VStack(alignment: .leading, spacing: JTSpacing.s) {
                Text("Objectif actif")
                    .font(JTTypography.eyebrow)
                    .textCase(.uppercase)
                    .foregroundStyle(JTColors.textSecondary)
                Text(goalTitle(goal))
                    .font(JTTypography.cardTitle)
                    .foregroundStyle(JTColors.textPrimary)
                goalDetails(goal)
            }
        }
    }

    private func goalCard(_ goal: Goal) -> some View {
        JTGlassCard {
            VStack(alignment: .leading, spacing: JTSpacing.s) {
                HStack(alignment: .firstTextBaseline) {
                    Text(goalTitle(goal))
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.textPrimary)
                    Spacer()
                    if goal.isActive {
                        Text("Actif")
                            .font(JTTypography.caption.weight(.semibold))
                            .foregroundStyle(JTColors.accentCyanDark)
                            .padding(.horizontal, JTSpacing.s)
                            .padding(.vertical, 4)
                            .background(JTColors.chipBackground, in: Capsule())
                    }
                }
                goalDetails(goal)
            }
        }
    }

    private func goalDetails(_ goal: Goal) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if !goal.targetRoles.isEmpty {
                detailLine("Rôles", values: goal.targetRoles)
            }
            if !goal.sectors.isEmpty {
                detailLine("Secteurs", values: goal.sectors)
            }
            if !goal.locations.isEmpty {
                detailLine("Lieux", values: goal.locations)
            }
            if let personalTarget = goal.personalTarget {
                Text("\(personalTarget) candidatures / mois")
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.textSecondary)
            }
        }
    }

    private func detailLine(_ label: String, values: [String]) -> some View {
        Text("\(label) : \(values.prefix(3).joined(separator: ", "))")
            .font(JTTypography.caption)
            .foregroundStyle(JTColors.textSecondary)
            .lineLimit(2)
    }

    private func goalTitle(_ goal: Goal) -> String {
        if let targetTitle = goal.targetTitle, !targetTitle.isEmpty {
            return targetTitle
        }
        if let role = goal.targetRoles.first {
            return role
        }
        return "Objectif sans titre"
    }
}

#Preview {
    GoalsView()
}
