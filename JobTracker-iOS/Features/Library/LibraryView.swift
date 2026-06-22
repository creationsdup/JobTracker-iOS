import SwiftUI

struct LibraryView: View {
    @State private var viewModel = LibraryViewModel()

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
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
                title: "Impossible de charger la bibliothèque",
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
        ScrollView {
            VStack(alignment: .leading, spacing: JTSpacing.m) {
                Text("Bibliothèque")
                    .font(JTTypography.largeTitle)
                    .foregroundStyle(JTColors.textPrimary)

                summaryRow

                JTSearchBar(text: $viewModel.searchText, prompt: "Rechercher une expérience, une formation")

                filterChips

                if viewModel.filteredItems.isEmpty {
                    JTEmptyState(
                        iconName: "books.vertical",
                        title: "Bibliothèque vide",
                        message: "Importe ton CV ou ajoute une entrée pour commencer."
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.top, JTSpacing.xl)
                } else {
                    LazyVStack(spacing: JTSpacing.m) {
                        ForEach(viewModel.filteredItems) { item in
                            LibraryItemCard(item: item, dateFormatter: Self.dateFormatter)
                        }
                    }
                }
            }
            .padding(JTSpacing.m)
        }
    }

    private var summaryRow: some View {
        HStack(spacing: JTSpacing.m) {
            summaryStat(value: viewModel.experienceCount, label: "Expériences")
            summaryStat(value: viewModel.educationCount, label: "Formations")
            summaryStat(value: viewModel.skillsCount, label: "Compétences")
        }
    }

    private func summaryStat(value: Int, label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(JTTypography.cardTitle)
                .foregroundStyle(Color.white)
            Text(label)
                .font(JTTypography.caption)
                .foregroundStyle(Color.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, JTSpacing.s)
        .background(JTColors.primaryNavy, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: JTSpacing.s) {
                JTFilterChip(title: "Tout", isSelected: viewModel.selectedType == nil) {
                    viewModel.selectedType = nil
                }
                ForEach(LibraryItemType.allCases) { type in
                    JTFilterChip(title: type.displayName, isSelected: viewModel.selectedType == type) {
                        viewModel.selectedType = type
                    }
                }
            }
        }
    }
}

private struct LibraryItemCard: View {
    let item: LibraryItem
    let dateFormatter: DateFormatter

    var body: some View {
        JTGlassCard {
            VStack(alignment: .leading, spacing: JTSpacing.s) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                            .font(JTTypography.cardTitle)
                            .foregroundStyle(JTColors.textPrimary)
                        Text(item.organization)
                            .font(JTTypography.body)
                            .foregroundStyle(JTColors.textSecondary)
                    }
                    Spacer()
                    Text(item.type.displayName)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.accentCyan)
                        .padding(.horizontal, JTSpacing.s)
                        .padding(.vertical, 4)
                        .background(JTColors.chipBackground, in: Capsule())
                }

                Text(dateRangeText)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.textSecondary)

                if !item.skills.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: JTSpacing.xs) {
                            ForEach(item.skills, id: \.self) { skill in
                                Text(skill)
                                    .font(JTTypography.caption)
                                    .foregroundStyle(JTColors.primaryNavy)
                                    .padding(.horizontal, JTSpacing.s)
                                    .padding(.vertical, 4)
                                    .background(JTColors.chipBackground, in: Capsule())
                            }
                        }
                    }
                }
            }
        }
    }

    private var dateRangeText: String {
        let start = dateFormatter.string(from: item.startDate)
        let end = item.current ? "aujourd'hui" : item.endDate.map(dateFormatter.string) ?? ""
        return end.isEmpty ? start : "\(start) — \(end)"
    }
}

#Preview {
    LibraryView()
}
