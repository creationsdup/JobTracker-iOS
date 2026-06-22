import SwiftUI

struct JTStatusBadge: View {
    let status: ApplicationStatus

    var body: some View {
        Text(status.displayName)
            .font(JTTypography.caption)
            .foregroundStyle(Color.white)
            .padding(.horizontal, JTSpacing.s)
            .padding(.vertical, 4)
            .background(color, in: Capsule())
    }

    private var color: Color {
        switch status {
        case .toApply: JTColors.textSecondary
        case .applied: JTColors.accentCyan
        case .interview: JTColors.warning
        case .offer: JTColors.success
        case .rejected: JTColors.danger
        }
    }
}

#Preview {
    HStack {
        JTStatusBadge(status: .interview)
        JTStatusBadge(status: .offer)
    }
}
