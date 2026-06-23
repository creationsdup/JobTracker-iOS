import SwiftUI

struct JTFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(JTTypography.caption.weight(isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? JTColors.primaryNavy : JTColors.textSecondary)
                .padding(.horizontal, JTSpacing.m)
                .frame(minHeight: 44)
        }
        .background(isSelected ? JTColors.sky : JTColors.cardBackground, in: Capsule())
        .overlay(Capsule().strokeBorder(isSelected ? Color.clear : JTColors.borderSoft, lineWidth: 1))
        .buttonStyle(.jtPressable)
    }
}

#Preview {
    HStack {
        JTFilterChip(title: "Tout", isSelected: true) {}
        JTFilterChip(title: "Entretien", isSelected: false) {}
    }
    .padding()
}
