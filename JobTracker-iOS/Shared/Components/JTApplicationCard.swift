import SwiftUI

struct JTApplicationCard: View {
    let application: JobApplication
    let dateFormatter: DateFormatter

    var body: some View {
        JTCard {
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
                    JTStatusBadge(status: application.status)
                }

                HStack(spacing: JTSpacing.s) {
                    Text(application.priority.displayName)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                    if let location = application.location {
                        Label(location, systemImage: "mappin.and.ellipse")
                            .font(JTTypography.caption)
                            .foregroundStyle(JTColors.textSecondary)
                    }
                }

                if let nextFollowUpAt = application.nextFollowUpAt {
                    Label(
                        "Relance le \(dateFormatter.string(from: nextFollowUpAt))",
                        systemImage: "bell"
                    )
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.warning)
                } else if let appliedAt = application.appliedAt {
                    Text("Candidature envoyée le \(dateFormatter.string(from: appliedAt))")
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                }
            }
        }
    }
}

#Preview {
    JTApplicationCard(
        application: JobApplication(
            id: UUID(),
            userId: UUID(),
            companyName: "SNCF Voyageurs",
            jobTitle: "Chargé de gouvernance de projets innovants",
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
        dateFormatter: {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return formatter
        }()
    )
    .padding()
    .background(JTColors.appBackground)
}
