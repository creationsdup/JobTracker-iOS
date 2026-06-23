import SwiftUI

/// A compact KPI tile: colored icon pastille on top, a refined number, and a soft
/// gray label below. Used in KPI grids (Dashboard, Profile).
struct JTStatTile: View {
    let title: String
    let value: String
    let iconName: String
    let tint: Color

    /// A zero count reads as "nothing here yet" rather than a hard "0" — the icon
    /// and number both recede instead of shouting the same way a real count would.
    private var isEmpty: Bool { value == "0" }

    var body: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            ZStack {
                Circle().fill(isEmpty ? JTColors.borderSoft : tint)
                Image(systemName: iconName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(isEmpty ? JTColors.textSecondary.opacity(0.7) : JTColors.textPrimary)
            }
            .frame(width: 36, height: 36)

            Text(value)
                .font(.system(size: 24, weight: .semibold, design: .rounded))
                .foregroundStyle(isEmpty ? JTColors.textSecondary.opacity(0.7) : JTColors.textPrimary)
            Text(title)
                .font(JTTypography.caption)
                .foregroundStyle(JTColors.textSecondary)
                .lineLimit(1)
        }
        .padding(JTSpacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(JTColors.cardBackground, in: RoundedRectangle(cornerRadius: JTRadius.xl, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: JTRadius.xl, style: .continuous)
                .strokeBorder(JTColors.borderSoft.opacity(0.6), lineWidth: 1)
        )
        .jtShadow(.card)
    }
}

#Preview {
    HStack {
        JTStatTile(title: "Total", value: "12", iconName: "folder.fill", tint: JTColors.sky.opacity(0.35))
        JTStatTile(title: "En cours", value: "4", iconName: "clock.fill", tint: JTColors.teal.opacity(0.16))
    }
    .padding()
    .background(JTColors.appBackground)
}
