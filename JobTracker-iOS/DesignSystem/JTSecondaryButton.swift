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
        .background(JTColors.cardBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(JTColors.borderSoft, lineWidth: 1)
        )
        .buttonStyle(.plain)
    }
}

#Preview {
    JTSecondaryButton(title: "Retour") {}
        .padding()
}
