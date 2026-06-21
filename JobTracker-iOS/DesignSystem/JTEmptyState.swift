import SwiftUI

struct JTEmptyState: View {
    let iconName: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: JTSpacing.m) {
            Image(systemName: iconName)
                .font(.system(size: 40))
                .foregroundStyle(JTColors.textSecondary)
            Text(title)
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)
            Text(message)
                .font(JTTypography.body)
                .foregroundStyle(JTColors.textSecondary)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                JTPrimaryButton(title: actionTitle, action: action)
                    .padding(.horizontal, JTSpacing.xl)
            }
        }
        .padding(JTSpacing.xl)
    }
}

#Preview {
    JTEmptyState(
        iconName: "tray",
        title: "Aucune candidature pour le moment",
        message: "Ajoutez votre première candidature pour commencer votre suivi.",
        actionTitle: "Ajouter une candidature",
        action: {}
    )
}
