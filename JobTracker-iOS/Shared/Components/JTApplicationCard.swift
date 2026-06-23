import SwiftUI

struct JTApplicationCard: View {
    let application: JobApplication

    @State private var isFavorite = false

    var body: some View {
        HStack(alignment: .center, spacing: JTSpacing.m) {
            CompanyLogoView(companyName: application.companyName, size: 52)

            VStack(alignment: .leading, spacing: 3) {
                Text(application.companyName)
                    .font(JTTypography.cardTitle)
                    .foregroundStyle(JTColors.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Text(application.jobTitle)
                    .font(JTTypography.body)
                    .foregroundStyle(JTColors.textSecondary)
                    .lineLimit(1)
                    .truncationMode(.tail)

                if let dateText {
                    Text(dateText)
                        .font(JTTypography.caption)
                        .foregroundStyle(dateColor)
                        .padding(.top, 1)
                }
            }

            Spacer(minLength: JTSpacing.s)

            VStack(spacing: JTSpacing.s) {
                JTStatusBadge(status: application.status)
                favoriteButton
            }
        }
        .padding(JTSpacing.m)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: JTRadius.xl, style: .continuous))
        .background(JTColors.glassFill, in: RoundedRectangle(cornerRadius: JTRadius.xl, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: JTRadius.xl, style: .continuous)
                .strokeBorder(JTColors.glassBorder, lineWidth: 1)
        )
        .jtShadow(.card)
        .transition(.jtCardAppear)
    }

    private var favoriteButton: some View {
        Button {
            isFavorite.toggle()
        } label: {
            Image(systemName: isFavorite ? "star.fill" : "star")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(isFavorite ? JTColors.warning : JTColors.textSecondary.opacity(0.5))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.jtPressable)
        .accessibilityLabel(isFavorite ? "Retirer des favoris" : "Ajouter aux favoris")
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
        return "Il y a \(weeks) semaine\(weeks > 1 ? "s" : "")"
    }
}

#Preview {
    VStack(spacing: JTSpacing.s) {
        JTApplicationCard(
            application: JobApplication(
                id: UUID(),
                userId: UUID(),
                companyName: "SNCF Voyageurs",
                jobTitle: "Chargé de gouvernance",
                status: .interview,
                priority: .high,
                location: "Paris",
                contractType: "CDI",
                salary: nil,
                offerURL: nil,
                appliedAt: Date(),
                nextFollowUpAt: nil,
                notes: nil,
                createdAt: Date(),
                updatedAt: Date()
            )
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
