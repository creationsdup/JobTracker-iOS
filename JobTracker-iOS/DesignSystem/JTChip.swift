import SwiftUI

struct JTChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(JTTypography.caption)
                .foregroundStyle(isSelected ? JTColors.white : JTColors.textPrimary)
                .padding(.horizontal, JTSpacing.m)
                .frame(minHeight: 44)
        }
        .background(
            isSelected ? JTColors.accentBlue : JTColors.lightBlue,
            in: Capsule()
        )
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack {
        JTChip(title: "Tout", isSelected: true) {}
        JTChip(title: "Entretien", isSelected: false) {}
    }
    .padding()
}
