import SwiftUI

struct DashboardView: View {
    @State private var viewModel = DashboardViewModel()
    @AppStorage("dashboard.kpiDisplayMode") private var kpiDisplayMode: DashboardKPIDisplayMode = .cases
    @State private var selectedActionIndex = 0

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
                    overviewCard
                    weeklyGoalCard
                    actionsSection
                }
                .padding(.horizontal, JTLayout.screenHorizontalPadding)
                .padding(.top, JTLayout.screenTopPadding + JTSpacing.s)
                .padding(.bottom, JTLayout.contentBottomClearance)
            }
            .transition(.opacity.combined(with: .move(edge: .bottom)))
            .onChange(of: viewModel.actions.count) { _, newCount in
                if selectedActionIndex >= newCount {
                    selectedActionIndex = max(0, newCount - 1)
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: JTSpacing.xs) {
            JTPageHeader(title: "Bonjour Maël 👋")
            Text(Self.dateFormatter.string(from: Date()).capitalized)
                .font(JTTypography.caption)
                .foregroundStyle(JTColors.textSecondary.opacity(0.85))
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Vue d'ensemble

    private var statusSegments: [JTDonutSegment] {
        let counts = Dictionary(uniqueKeysWithValues: viewModel.pipelineCounts.map { ($0.status, $0.count) })
        return [
            JTDonutSegment(label: "À postuler", value: counts[.toApply] ?? 0, color: JTColors.sky),
            JTDonutSegment(label: "En cours", value: counts[.applied] ?? 0, color: JTColors.teal),
            JTDonutSegment(label: "Entretiens", value: counts[.interview] ?? 0, color: JTColors.amber),
            JTDonutSegment(label: "Offres", value: counts[.offer] ?? 0, color: JTColors.success),
            JTDonutSegment(label: "Refusées", value: counts[.rejected] ?? 0, color: JTColors.danger)
        ]
    }

    private var overviewCard: some View {
        JTFlatCard {
            VStack(alignment: .leading, spacing: JTSpacing.m) {
                HStack {
                    Text("Vue d'ensemble")
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.textPrimary)
                    Spacer()
                    KPIDisplayModeToggle(mode: $kpiDisplayMode)
                }

                switch kpiDisplayMode {
                case .cases:
                    kpiGrid
                case .graph:
                    JTDonutChart(
                        segments: statusSegments,
                        centerLabel: "total",
                        diameter: 140,
                        lineWidth: 14,
                        layout: .belowLegend
                    )
                    .padding(.top, JTSpacing.s)
                }
            }
        }
    }

    private var kpiGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: JTSpacing.s) {
            JTFlatStatTile(title: "Total", value: "\(viewModel.totalCount)", tint: JTColors.sky.opacity(0.35))
            JTFlatStatTile(title: "En cours", value: "\(viewModel.inProgressCount)", tint: JTColors.statusTint(.applied))
            JTFlatStatTile(title: "Entretiens", value: "\(viewModel.interviewCount)", tint: JTColors.statusTint(.interview))
            JTFlatStatTile(title: "Offres", value: "\(viewModel.offerCount)", tint: JTColors.statusTint(.offer))
        }
    }

    // MARK: Objectif de la semaine

    private var weeklyGoalCard: some View {
        JTFlatCard {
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

    // MARK: Prochaines actions

    private var actionsSection: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            HStack(spacing: JTSpacing.s) {
                Text("Prochaines actions")
                    .font(JTTypography.sectionTitle)
                    .foregroundStyle(JTColors.textPrimary)
                if !viewModel.actions.isEmpty {
                    Text("\(viewModel.actions.count)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                        .background(JTColors.primaryNavy, in: Circle())
                }
            }

            if viewModel.actions.isEmpty {
                actionCard(
                    DashboardAction(
                        id: UUID(),
                        iconName: "checkmark.circle",
                        tint: JTColors.success,
                        title: "Aucune action en attente",
                        subtitle: "Ton pipeline est à jour."
                    )
                )
            } else {
                TabView(selection: $selectedActionIndex) {
                    ForEach(Array(viewModel.actions.enumerated()), id: \.offset) { index, action in
                        actionCard(action)
                            .tag(index)
                    }
                }
                .frame(height: 100)
                .tabViewStyle(.page(indexDisplayMode: .never))

                if viewModel.actions.count > 1 {
                    HStack(spacing: 5) {
                        ForEach(viewModel.actions.indices, id: \.self) { index in
                            Circle()
                                .fill(index == selectedActionIndex ? JTColors.primaryNavy : JTColors.borderSoft)
                                .frame(width: 6, height: 6)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private func actionCard(_ action: DashboardAction) -> some View {
        HStack(alignment: .top, spacing: JTSpacing.m) {
            ZStack {
                RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous)
                    .fill(action.tint)
                Image(systemName: action.iconName)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 42, height: 42)

            VStack(alignment: .leading, spacing: JTSpacing.xs) {
                Text(action.title)
                    .font(JTTypography.cardTitle)
                    .foregroundStyle(JTColors.textPrimary)
                Text(action.subtitle)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.textSecondary)
            }
            Spacer()
        }
        .padding(JTSpacing.m)
        .background(action.tint.opacity(0.14), in: RoundedRectangle(cornerRadius: JTRadius.xl, style: .continuous))
    }
}

/// Small pill-shaped segmented control toggling the "Vue d'ensemble" card
/// between its Cases and Graph display modes.
private struct KPIDisplayModeToggle: View {
    @Binding var mode: DashboardKPIDisplayMode

    var body: some View {
        HStack(spacing: 2) {
            modeButton(.cases, label: "Cases")
            modeButton(.graph, label: "Graph")
        }
        .padding(3)
        .background(JTColors.sky.opacity(0.25), in: Capsule())
    }

    private func modeButton(_ value: DashboardKPIDisplayMode, label: String) -> some View {
        Button {
            withAnimation(.snappy(duration: 0.2)) { mode = value }
        } label: {
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(mode == value ? .white : JTColors.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(mode == value ? JTColors.primaryNavy : Color.clear, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    DashboardView()
}
