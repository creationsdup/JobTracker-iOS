import SwiftUI

/// A screen's main header: a title with an optional subtitle right below it.
/// Used at the top of every tab-root screen so title/subtitle sizing and spacing
/// stay identical everywhere.
struct JTPageHeader: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: JTSpacing.xs) {
            Text(title)
                .font(JTTypography.pageTitle)
                .foregroundStyle(JTColors.textPrimary)
            if let subtitle {
                Text(subtitle)
                    .font(JTTypography.subtitle)
                    .foregroundStyle(JTColors.textSecondary)
                    .lineSpacing(2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    JTPageHeader(title: "Bonjour Maël 👋", subtitle: "Voici le suivi de tes candidatures")
        .padding()
        .background(JTColors.appBackground)
}
