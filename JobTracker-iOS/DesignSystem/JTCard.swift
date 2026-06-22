import SwiftUI

struct JTCard<Content: View>: View {
    var cornerRadius: CGFloat = 24
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(JTSpacing.m)
            .background(JTColors.cardBackground, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(JTColors.borderSoft.opacity(0.6), lineWidth: 1)
            )
            .shadow(color: JTColors.primaryNavy.opacity(0.06), radius: 16, x: 0, y: 6)
    }
}

#Preview {
    JTCard {
        Text("Candidature SNCF Voyageurs")
            .font(JTTypography.cardTitle)
    }
    .padding()
    .background(JTColors.appBackground)
}
