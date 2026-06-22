import SwiftUI

struct JTFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(JTTypography.caption)
                .foregroundStyle(isSelected ? Color.white : JTColors.textPrimary)
                .padding(.horizontal, JTSpacing.m)
                .frame(minHeight: 44)
        }
        .background(isSelected ? JTColors.accentCyan : .clear, in: Capsule())
        .background(.ultraThinMaterial, in: Capsule())
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack {
        JTFilterChip(title: "Tout", isSelected: true) {}
        JTFilterChip(title: "Entretien", isSelected: false) {}
    }
    .padding()
}
