import SwiftUI

struct JTSecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(JTTypography.cardTitle)
                .foregroundStyle(JTColors.textPrimary)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .background(JTColors.cardBackground, in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous)
                .strokeBorder(JTColors.borderSoft, lineWidth: 1)
        )
        .buttonStyle(.jtPressable)
    }
}

#Preview {
    JTSecondaryButton(title: "Retour") {}
        .padding()
}
