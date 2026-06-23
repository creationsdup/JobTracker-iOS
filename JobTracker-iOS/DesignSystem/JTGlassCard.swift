import SwiftUI

struct JTGlassCard<Content: View>: View {
    var cornerRadius: CGFloat = JTRadius.xl
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(JTSpacing.m)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .background(
                JTColors.glassFill,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(JTColors.glassBorder, lineWidth: 1)
            )
            .jtShadow(.card)
            .transition(.jtCardAppear)
    }
}

#Preview {
    JTGlassCard {
        Text("Candidature SNCF Voyageurs")
            .font(JTTypography.cardTitle)
    }
    .padding()
    .background(JTColors.appBackground)
}
