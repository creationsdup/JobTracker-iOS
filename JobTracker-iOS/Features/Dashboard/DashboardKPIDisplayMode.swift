import Foundation

/// Which of the two views the Dashboard's "Vue d'ensemble" card shows. Backed by
/// `@AppStorage` in `DashboardView` (key `"dashboard.kpiDisplayMode"`) so the
/// user's choice persists across launches.
enum DashboardKPIDisplayMode: String {
    case cases
    case graph
}
