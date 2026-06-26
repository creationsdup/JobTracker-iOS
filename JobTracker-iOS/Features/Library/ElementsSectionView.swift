import SwiftUI

struct ElementsSectionView: View {
    let viewModel: LibraryViewModel
    let cvNames: [UUID: String]

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: JTLayout.sectionSpacing) {
            summaryRow

            if viewModel.filteredItems.isEmpty {
                JTEmptyState(
                    iconName: "books.vertical",
                    title: "Aucun élément",
                    message: "Importe un CV pour en extraire automatiquement tes expériences."
                )
                .frame(maxWidth: .infinity)
            } else {
                ForEach(viewModel.groupedFilteredItems, id: \.type) { group in
                    VStack(alignment: .leading, spacing: JTSpacing.s) {
                        HStack {
                            Text(group.type.displayName)
                                .font(JTTypography.sectionTitle)
                                .foregroundStyle(JTColors.textPrimary)
                            Spacer()
                            Text("\(group.items.count)")
                                .font(JTTypography.caption)
                                .foregroundStyle(JTColors.textSecondary)
                        }
                        ForEach(group.items) { item in
                            LibraryItemCard(
                                item: item,
                                sourceCVName: LibraryViewModel.sourceName(for: item, names: cvNames),
                                dateFormatter: Self.dateFormatter
                            )
                        }
                    }
                }
            }
        }
    }

    private var summaryRow: some View {
        HStack(spacing: JTSpacing.m) {
            summaryStat(value: viewModel.experienceCount, label: "Expériences", tint: JTColors.sky.opacity(0.35), valueColor: JTColors.accentCyanDark)
            summaryStat(value: viewModel.educationCount, label: "Formations", tint: JTColors.success.opacity(0.16), valueColor: JTColors.success)
            summaryStat(value: viewModel.skillsCount, label: "Compétences", tint: JTColors.amber.opacity(0.18), valueColor: JTColors.warning)
        }
    }

    private func summaryStat(value: Int, label: String, tint: Color, valueColor: Color) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(JTTypography.statValue)
                .foregroundStyle(valueColor)
            Text(label)
                .font(JTTypography.caption)
                .foregroundStyle(JTColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, JTSpacing.s)
        .background(tint, in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
    }
}

private struct LibraryItemCard: View {
    let item: LibraryItem
    let sourceCVName: String?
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

                if let sourceCVName {
                    Label("Extrait de \(sourceCVName)", systemImage: "doc.richtext")
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.accentCyanDark)
                        .padding(.horizontal, JTSpacing.s)
                        .padding(.vertical, 4)
                        .background(JTColors.chipBackground, in: Capsule())
                }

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
