import SwiftUI

struct JTStatusBadge: View {
    let status: ApplicationStatus

    var body: some View {
        Text(status.displayName)
            .font(JTTypography.caption.weight(.semibold))
            .foregroundStyle(JTColors.statusText(status))
            .padding(.horizontal, JTSpacing.s)
            .padding(.vertical, 5)
            .background(JTColors.statusTint(status), in: Capsule())
    }
}

#Preview {
    HStack {
        JTStatusBadge(status: .interview)
        JTStatusBadge(status: .offer)
    }
}
