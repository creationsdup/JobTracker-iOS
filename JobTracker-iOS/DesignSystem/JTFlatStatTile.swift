import SwiftUI

/// A flat KPI tile: a solid tinted background, a bold number, and a soft gray
/// label below — no icon, no border, no shadow. Used in the Dashboard's
/// "Vue d'ensemble" card (Cases mode) in place of `JTStatTile`'s glass look.
struct JTFlatStatTile: View {
    let title: String
    let value: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: JTSpacing.xs) {
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(JTColors.textPrimary)
            Text(title)
                .font(JTTypography.caption)
                .foregroundStyle(JTColors.textSecondary)
                .lineLimit(1)
        }
        .padding(JTSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tint, in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
    }
}

#Preview {
    HStack {
        JTFlatStatTile(title: "Total", value: "12", tint: JTColors.sky.opacity(0.35))
        JTFlatStatTile(title: "En cours", value: "5", tint: JTColors.statusTint(.applied))
    }
    .padding()
    .background(JTColors.appBackground)
}
