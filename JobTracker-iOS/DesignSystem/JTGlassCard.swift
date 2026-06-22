import SwiftUI

struct JTGlassCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        JTCard(cornerRadius: 20) { content }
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
