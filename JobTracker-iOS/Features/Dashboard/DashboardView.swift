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
                .background(JTColors.background)
                .navigationBarTitleDisplayMode(.inline)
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
                title: "Impossible de charger le tableau de bord",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await viewModel.load() } }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded:
            ScrollView {
                VStack(alignment: .leading, spacing: JTSpacing.l) {
                    header
                    kpiGrid
                    pipelineSection
                }
                .padding(JTSpacing.m)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: JTSpacing.xs) {
            Text("Bonjour Maël 👋")
                .font(JTTypography.largeTitle)
                .foregroundStyle(JTColors.textPrimary)
            Text(Self.dateFormatter.string(from: Date()).capitalized)
                .font(JTTypography.body)
                .foregroundStyle(JTColors.textSecondary)
        }
    }

    private var kpiGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: JTSpacing.m) {
            KPICard(title: "Candidatures", value: "\(viewModel.totalCount)", iconName: "paperplane", tint: JTColors.accentBlue)
            KPICard(title: "En cours", value: "\(viewModel.inProgressCount)", iconName: "clock", tint: JTColors.warning)
            KPICard(title: "Entretiens", value: "\(viewModel.interviewCount)", iconName: "person.2", tint: JTColors.success)
            KPICard(title: "Offres", value: "\(viewModel.offerCount)", iconName: "gift", tint: JTColors.deepBlue)
            KPICard(title: "Taux de conversion", value: "\(viewModel.conversionRate)%", iconName: "chart.line.uptrend.xyaxis", tint: JTColors.navyDark)
        }
    }

    private var pipelineSection: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            Text("Pipeline des candidatures")
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)

            JTGlassCard {
                HStack {
                    ForEach(viewModel.pipelineCounts, id: \.status) { entry in
                        VStack(spacing: JTSpacing.xs) {
                            Text("\(entry.count)")
                                .font(JTTypography.cardTitle)
                                .foregroundStyle(JTColors.textPrimary)
                            Text(entry.status.displayName)
                                .font(JTTypography.caption)
                                .foregroundStyle(JTColors.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }
}

private struct KPICard: View {
    let title: String
    let value: String
    let iconName: String
    let tint: Color

    var body: some View {
        JTGlassCard {
            VStack(alignment: .leading, spacing: JTSpacing.s) {
                Image(systemName: iconName)
                    .font(.system(size: 20))
                    .foregroundStyle(tint)
                Text(value)
                    .font(JTTypography.largeTitle)
                    .foregroundStyle(JTColors.textPrimary)
                Text(title)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    DashboardView()
}
