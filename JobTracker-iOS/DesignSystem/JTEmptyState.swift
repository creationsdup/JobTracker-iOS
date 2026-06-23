import SwiftUI

struct JTEmptyState: View {
    let iconName: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: JTSpacing.m) {
            ZStack {
                Circle().fill(JTColors.sky.opacity(0.35))
                Image(systemName: iconName)
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(JTColors.accentCyanDark)
            }
            .frame(width: 72, height: 72)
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
        .frame(maxWidth: .infinity)
        .background(JTColors.glassFill, in: RoundedRectangle(cornerRadius: JTRadius.xl, style: .continuous))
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
