import SwiftUI

struct JTStatCard: View {
    let title: String
    let value: String
    let iconName: String
    var isFullWidth: Bool = false
    var isCompact: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: isCompact ? JTSpacing.xs : JTSpacing.s) {
            ZStack {
                Circle().fill(Color.white.opacity(0.15))
                Image(systemName: iconName)
                    .font(isCompact ? .caption : .subheadline)
                    .foregroundStyle(Color.white)
            }
            .frame(width: isCompact ? 24 : 32, height: isCompact ? 24 : 32)

            Text(value)
                .font(isCompact ? JTTypography.cardTitle : JTTypography.statValue)
                .foregroundStyle(Color.white)

            Text(title)
                .font(JTTypography.eyebrow)
                .textCase(.uppercase)
                .tracking(0.6)
                .foregroundStyle(Color.white.opacity(0.8))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(isCompact ? JTSpacing.s : JTSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(JTColors.primaryNavy, in: RoundedRectangle(cornerRadius: isCompact ? JTRadius.md : JTRadius.xl, style: .continuous))
    }
}

#Preview {
    HStack {
        JTStatCard(title: "Candidatures", value: "12", iconName: "paperplane.fill")
        JTStatCard(title: "Entretiens", value: "3", iconName: "person.2.fill")
    }
    .padding()
}
