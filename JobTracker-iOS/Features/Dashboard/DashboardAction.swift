import SwiftUI

/// A single actionable reminder shown in the Dashboard's "Prochaines actions"
/// carousel — e.g. a follow-up to send, an interview to prepare, or a nudge
/// toward this week's application goal.
struct DashboardAction {
    let id: UUID
    let iconName: String
    let tint: Color
    let title: String
    let subtitle: String
}
