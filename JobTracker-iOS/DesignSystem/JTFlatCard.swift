import SwiftUI

/// A flat/mat card: opaque white fill, no border, no shadow — it blends into the
/// white app background, relying on spacing/content alone for separation. Used on
/// the Dashboard in place of `JTGlassCard`'s translucent glass look.
struct JTFlatCard<Content: View>: View {
    var cornerRadius: CGFloat = JTRadius.xl
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(JTSpacing.m)
            .background(JTColors.cardBackground, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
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
