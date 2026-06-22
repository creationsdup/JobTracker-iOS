import SwiftUI

/// Displays a 0-100 match/confidence score as a colored badge.
/// Not wired into any screen yet — no `JobApplication` field currently holds a match score.
struct JTMatchBadge: View {
    let score: Int

    var body: some View {
        Text("\(score)%")
            .font(JTTypography.caption)
            .foregroundStyle(Color.white)
            .padding(.horizontal, JTSpacing.s)
            .padding(.vertical, 4)
            .background(color, in: Capsule())
    }

    private var color: Color {
        switch score {
        case 75...: JTColors.success
        case 50..<75: JTColors.warning
        default: JTColors.danger
        }
    }
}

#Preview {
    HStack {
        JTMatchBadge(score: 92)
        JTMatchBadge(score: 61)
        JTMatchBadge(score: 30)
    }
}
