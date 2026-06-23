import SwiftUI

struct JTApplicationCard: View {
    let application: JobApplication
    var isFavorite: Bool = false

    @AppStorage(JTPreferenceKey.showApplicationStatusBar) private var showStatusBar = false

    var body: some View {
        HStack(alignment: .center, spacing: JTSpacing.m) {
            if showStatusBar {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(JTColors.statusBarColor(application.status))
                    .frame(width: 4)
            }

            CompanyLogoView(companyName: application.companyName, size: 36)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(application.companyName)
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.textPrimary)
                        .lineLimit(1)
                        .truncationMode(.tail)

                    if isFavorite {
                        Image(systemName: "star.fill")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(JTColors.warning)
                    }
                }

                Text(application.jobTitle)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.textSecondary)
                    .lineLimit(2)
                    .truncationMode(.tail)
            }
            .frame(maxWidth: 190, alignment: .leading)

            Spacer(minLength: JTSpacing.s)

            VStack(alignment: .trailing, spacing: 3) {
                JTStatusBadge(status: application.status)
                if let dateText {
                    Text(dateText)
                        .font(JTTypography.caption)
                        .foregroundStyle(dateColor)
                }
            }
        }
        .padding(.vertical, JTSpacing.s)
        .padding(.trailing, JTSpacing.xs)
        .transition(.jtCardAppear)
    }

    private var dateText: String? {
        if let nextFollowUpAt = application.nextFollowUpAt {
            return relativeText(for: nextFollowUpAt)
        }
        if let appliedAt = application.appliedAt {
            return relativeText(for: appliedAt)
        }
        return nil
    }

    private var dateColor: Color {
        application.nextFollowUpAt == nil ? JTColors.textSecondary.opacity(0.75) : JTColors.warning
    }

    private func relativeText(for date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return "Aujourd'hui" }
        if calendar.isDateInYesterday(date) { return "Hier" }

        let days = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: date),
            to: calendar.startOfDay(for: Date())
        ).day ?? 0

        if days < 7 {
            return "Il y a \(days) jour\(days > 1 ? "s" : "")"
        }
        let weeks = days / 7
        return "Il y a \(weeks) sem."
    }
}

#Preview {
    VStack(spacing: JTSpacing.s) {
        JTApplicationCard(
            application: JobApplication(
                id: UUID(),
                userId: UUID(),
                companyName: "SNCF Voyageurs",
                jobTitle: "Chargé de gouvernance des projets innovants",
                status: .interview,
                priority: .high,
                location: "Paris",
                contractType: "CDI",
                salary: nil,
                offerURL: nil,
                appliedAt: Date(),
                nextFollowUpAt: Date(),
                notes: nil,
                createdAt: Date(),
                updatedAt: Date()
            ),
            isFavorite: true
        )
        JTApplicationCard(
            application: JobApplication(
                id: UUID(),
                userId: UUID(),
                companyName: "Airbus",
                jobTitle: "UX Designer",
                status: .applied,
                priority: .medium,
                location: "Toulouse",
                contractType: "CDI",
                salary: nil,
                offerURL: nil,
                appliedAt: Date().addingTimeInterval(-86400 * 2),
                nextFollowUpAt: nil,
                notes: nil,
                createdAt: Date(),
                updatedAt: Date()
            )
        )
    }
    .padding()
    .background(JTColors.appBackground)
}
