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
                .background(JTColors.appBackground)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar(.hidden, for: .tabBar)
                .onAppear { Task { await viewModel.load() } }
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
        VStack(alignment: .leading, spacing: 2) {
            Text("Bonjour Maël 👋")
                .font(JTTypography.cardTitle)
                .foregroundStyle(JTColors.textPrimary)
            Text(Self.dateFormatter.string(from: Date()).capitalized)
                .font(JTTypography.caption)
                .foregroundStyle(JTColors.textSecondary)
        }
    }

    private var kpiGrid: some View {
        VStack(spacing: JTSpacing.m) {
            HStack(spacing: JTSpacing.m) {
                KPICard(title: "Candidatures", value: "\(viewModel.totalCount)", iconName: "paperplane.fill")
                KPICard(title: "En cours", value: "\(viewModel.inProgressCount)", iconName: "waveform.path.ecg")
            }
            HStack(spacing: JTSpacing.m) {
                KPICard(title: "Entretiens", value: "\(viewModel.interviewCount)", iconName: "person.2.fill")
                KPICard(title: "Offres", value: "\(viewModel.offerCount)", iconName: "trophy.fill")
            }
            KPICard(title: "Taux de conversion", value: "\(viewModel.conversionRate)%", iconName: "chart.line.uptrend.xyaxis")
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

    var body: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            ZStack {
                Circle().fill(Color.white.opacity(0.15))
                Image(systemName: iconName)
                    .font(.system(size: 14))
                    .foregroundStyle(Color.white)
            }
            .frame(width: 32, height: 32)

            Text(value)
                .font(JTTypography.largeTitle)
                .foregroundStyle(Color.white)
            Text(title)
                .font(JTTypography.caption)
                .foregroundStyle(Color.white.opacity(0.8))
        }
        .padding(JTSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(JTColors.primaryNavy, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

#Preview {
    DashboardView()
}
