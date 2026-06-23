import SwiftUI

/// A flat/mat card: opaque white fill, no border, near-invisible shadow. Used on the
/// Dashboard in place of `JTGlassCard`'s translucent glass look.
struct JTFlatCard<Content: View>: View {
    var cornerRadius: CGFloat = JTRadius.xl
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(JTSpacing.m)
            .background(JTColors.cardBackground, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .jtShadow(.flat)
    }
}

#Preview {
    JTFlatCard {
        Text("Candidature SNCF Voyageurs")
            .font(JTTypography.cardTitle)
    }
    .padding()
    .background(JTColors.appBackground)
}
