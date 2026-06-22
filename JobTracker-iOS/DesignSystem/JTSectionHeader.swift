import SwiftUI

struct JTSectionHeader: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.accentCyanDark)
            }
        }
    }
}

#Preview {
    JTSectionHeader(title: "Pipeline des candidatures")
}
