# Dashboard (Accueil) Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Condense the Dashboard screen from 6 sections to 4 (header, KPI/donut "Vue d'ensemble" card, "Objectif de la semaine", "Prochaines actions" carousel), restyle its cards from translucent glass to flat/mat, and persist a Cases/Graph KPI display preference.

**Architecture:** Two new small, reusable DesignSystem components (`JTFlatCard`, `JTFlatStatTile`) scoped to this screen for now; one additive layout option on the existing `JTDonutChart`; a new pure `DashboardActionBuilder` that consolidates three pieces of `DashboardViewModel` logic that are scattered today (`nextActionTitle`/`nextActionSubtitle`/`todayActions`) into one ordered `[DashboardAction]` list; `DashboardView` rewritten to assemble the four sections with an `@AppStorage`-backed mode toggle and a paging `TabView` carousel.

**Tech Stack:** SwiftUI, `@Observable` view models (Swift Observation framework), XCTest, `@AppStorage`.

## Global Constraints

- No change to `JTColors` tokens, the five-color palette, or any screen other than Dashboard (per [[2026-06-23-dashboard-redesign-design]]).
- No change to `MainTabView`, navigation, or the tab bar.
- No change to `JTSpacing`, `JTTypography`, or `JTRadius` scales — reuse existing values only.
- No backend/API changes — `ApplicationService.fetchAll()` remains the only data source.
- `JTGlassCard`, `JTStatTile`, and `JTDonutChart`'s existing default (side-legend) behavior must keep working unmodified for their other call sites (`ProfileView`, `LibraryView`, `GoalsView`, `LoginView`, `SignUpView`).
- AppStorage key for the KPI toggle: `"dashboard.kpiDisplayMode"`. Default mode: `.cases`.
- "Prochaines actions" list is capped at 3 items, same cap as today's `todayActions`.
- Action order when multiple apply: follow-up reminder, then interview-prep reminder, then weekly-goal-shortfall reminder — same order as today's `todayActions`.

---

## File Structure

| File | Change |
|---|---|
| `JobTracker-iOS/DesignSystem/JTTheme.swift` | Modify — add `JTShadowStyle.flat` token |
| `JobTracker-iOS/DesignSystem/JTFlatCard.swift` | New — flat/mat card container |
| `JobTracker-iOS/DesignSystem/JTFlatStatTile.swift` | New — flat KPI tile (no icon, no border) |
| `JobTracker-iOS/DesignSystem/JTDonutChart.swift` | Modify — add `JTDonutChartLayout` + `layout` param, additive only |
| `JobTracker-iOS/Features/Dashboard/DashboardAction.swift` | New — `DashboardAction` model |
| `JobTracker-iOS/Features/Dashboard/DashboardActionBuilder.swift` | New — pure builder consolidating the 3 reminder rules |
| `JobTracker-iOS/Features/Dashboard/DashboardKPIDisplayMode.swift` | New — `DashboardKPIDisplayMode` enum (`.cases` / `.graph`) |
| `JobTracker-iOS/Features/Dashboard/DashboardViewModel.swift` | Modify — drop `nextActionTitle`/`nextActionSubtitle`/`todayActions`/`recentApplications`/`nextFollowUpApplication`, add `actions` |
| `JobTracker-iOS/Features/Dashboard/DashboardView.swift` | Modify — rewrite body into the 4 new sections |
| `JobTrackerTests/Features/DashboardActionBuilderTests.swift` | New — unit tests for the builder |

---

### Task 1: `JTShadowStyle.flat` token + `JTFlatCard`

**Files:**
- Modify: `JobTracker-iOS/DesignSystem/JTTheme.swift`
- Create: `JobTracker-iOS/DesignSystem/JTFlatCard.swift`

**Interfaces:**
- Produces: `JTShadowStyle.flat: JTShadowStyle` (static property on existing `JTShadowStyle`)
- Produces: `struct JTFlatCard<Content: View>: View { var cornerRadius: CGFloat = JTRadius.xl; @ViewBuilder let content: Content }`

This card has no behavior to unit test — it's pure layout. Verification is a successful build (Step 3).

- [ ] **Step 1: Add the `flat` shadow token**

In `JobTracker-iOS/DesignSystem/JTTheme.swift`, find the `JTShadowStyle` struct (it currently has `.card` and `.floating`). Add a third static value right after `.floating`:

```swift
    /// Near-invisible shadow for the flat/mat card style (Dashboard) — just enough
    /// lift to separate a card from the white background, no visible halo.
    static let flat = JTShadowStyle(color: Color(hex: 0x1E325A).opacity(0.04), radius: 6, x: 0, y: 3)
```

- [ ] **Step 2: Create `JTFlatCard`**

Create `JobTracker-iOS/DesignSystem/JTFlatCard.swift`:

```swift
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
```

- [ ] **Step 3: Verify the project builds**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -30`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 4: Commit**

```bash
git add JobTracker-iOS/DesignSystem/JTTheme.swift JobTracker-iOS/DesignSystem/JTFlatCard.swift
git commit -m "Add JTShadowStyle.flat token and JTFlatCard component"
```

---

### Task 2: `JTFlatStatTile`

**Files:**
- Create: `JobTracker-iOS/DesignSystem/JTFlatStatTile.swift`

**Interfaces:**
- Produces: `struct JTFlatStatTile: View { let title: String; let value: String; let tint: Color }`

- [ ] **Step 1: Create `JTFlatStatTile`**

Create `JobTracker-iOS/DesignSystem/JTFlatStatTile.swift`:

```swift
import SwiftUI

/// A flat KPI tile: a solid tinted background, a bold number, and a soft gray
/// label below — no icon, no border, no shadow. Used in the Dashboard's
/// "Vue d'ensemble" card (Cases mode) in place of `JTStatTile`'s glass look.
struct JTFlatStatTile: View {
    let title: String
    let value: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: JTSpacing.xs) {
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(JTColors.textPrimary)
            Text(title)
                .font(JTTypography.caption)
                .foregroundStyle(JTColors.textSecondary)
                .lineLimit(1)
        }
        .padding(JTSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tint, in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
    }
}

#Preview {
    HStack {
        JTFlatStatTile(title: "Total", value: "12", tint: JTColors.sky.opacity(0.35))
        JTFlatStatTile(title: "En cours", value: "5", tint: JTColors.statusTint(.applied))
    }
    .padding()
    .background(JTColors.appBackground)
}
```

- [ ] **Step 2: Verify the project builds**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -30`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 3: Commit**

```bash
git add JobTracker-iOS/DesignSystem/JTFlatStatTile.swift
git commit -m "Add JTFlatStatTile component"
```

---

### Task 3: `belowLegend` layout on `JTDonutChart`

**Files:**
- Modify: `JobTracker-iOS/DesignSystem/JTDonutChart.swift`

**Interfaces:**
- Produces: `enum JTDonutChartLayout { case sideLegend, belowLegend }`
- Modifies: `JTDonutChart` gains `var layout: JTDonutChartLayout = .sideLegend` — default preserves today's behavior for `ProfileView`'s existing call site.

This is additive UI layout only — no new logic to unit test. Verification is a build, plus a manual check that `ProfileView`'s donut (unchanged call site) still renders side-by-side.

- [ ] **Step 1: Add the layout enum and `layout` parameter**

Replace the full contents of `JobTracker-iOS/DesignSystem/JTDonutChart.swift` with:

```swift
import SwiftUI

/// One slice of a `JTDonutChart`: a label, its value, and the tint used for both
/// the ring segment and its legend dot.
struct JTDonutSegment: Identifiable {
    let label: String
    let value: Int
    let color: Color

    var id: String { label }
}

/// Where `JTDonutChart` places its legend relative to the ring.
enum JTDonutChartLayout {
    /// Ring on the left, a vertical dot+label+value legend on the right. The
    /// original/default layout (Profile's stats card).
    case sideLegend
    /// Ring centered, a horizontal dot+label legend (no values) below it. Used
    /// by the Dashboard's "Vue d'ensemble" card in Graph mode, where the ring's
    /// center label already shows the total.
    case belowLegend
}

/// A donut/ring chart with a total in the center and a legend. The ring animates
/// in with a fluid sweep the first time it appears.
struct JTDonutChart: View {
    let segments: [JTDonutSegment]
    var centerLabel: String = "Total"
    var diameter: CGFloat = 132
    var lineWidth: CGFloat = 18
    var layout: JTDonutChartLayout = .sideLegend

    @State private var progress: CGFloat = 0

    private var total: Int { segments.reduce(0) { $0 + $1.value } }

    var body: some View {
        Group {
            switch layout {
            case .sideLegend:
                HStack(spacing: JTSpacing.l) {
                    ring
                        .frame(width: diameter, height: diameter)
                    sideLegend
                }
            case .belowLegend:
                VStack(spacing: JTSpacing.m) {
                    ring
                        .frame(width: diameter, height: diameter)
                    belowLegendView
                }
                .frame(maxWidth: .infinity)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.1)) { progress = 1 }
        }
    }

    private var ring: some View {
        ZStack {
            Circle()
                .stroke(JTColors.borderSoft, lineWidth: lineWidth)

            ForEach(Array(segments.enumerated()), id: \.element.id) { index, segment in
                let start = cumulativeFraction(before: index)
                let end = start + fraction(of: segment)
                Circle()
                    .trim(from: start * progress, to: end * progress)
                    .stroke(segment.color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }

            // Inset so the center text can never visually collide with the ring,
            // regardless of how many digits the total has.
            VStack(spacing: 2) {
                if total > 0 {
                    Text("\(total)")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(JTColors.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Text(centerLabel)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                } else {
                    Image(systemName: "tray")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(JTColors.textSecondary.opacity(0.5))
                }
            }
            .frame(width: diameter - (lineWidth * 2) - 12)
        }
    }

    private var sideLegend: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            ForEach(segments) { segment in
                HStack(spacing: JTSpacing.s) {
                    Circle()
                        .fill(segment.color)
                        .frame(width: 8, height: 8)
                    Text(segment.label)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                    Spacer(minLength: JTSpacing.xs)
                    Text("\(segment.value)")
                        .font(JTTypography.caption.weight(.semibold))
                        .foregroundStyle(JTColors.textPrimary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var belowLegendView: some View {
        HStack(spacing: JTSpacing.m) {
            ForEach(segments) { segment in
                HStack(spacing: JTSpacing.xs) {
                    Circle()
                        .fill(segment.color)
                        .frame(width: 8, height: 8)
                    Text(segment.label)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private func fraction(of segment: JTDonutSegment) -> CGFloat {
        guard total > 0 else { return 0 }
        return CGFloat(segment.value) / CGFloat(total)
    }

    private func cumulativeFraction(before index: Int) -> CGFloat {
        guard index > 0 else { return 0 }
        return segments[..<index].reduce(0) { $0 + fraction(of: $1) }
    }
}

#Preview("Side legend") {
    JTGlassCard {
        JTDonutChart(segments: [
            JTDonutSegment(label: "En cours", value: 4, color: JTColors.teal),
            JTDonutSegment(label: "Entretiens", value: 3, color: JTColors.amber),
            JTDonutSegment(label: "Offres", value: 2, color: JTColors.success),
            JTDonutSegment(label: "Refusées", value: 3, color: JTColors.danger)
        ])
    }
    .padding()
    .background(JTColors.appBackground)
}

#Preview("Below legend") {
    JTFlatCard {
        JTDonutChart(
            segments: [
                JTDonutSegment(label: "En cours", value: 4, color: JTColors.teal),
                JTDonutSegment(label: "Entretiens", value: 3, color: JTColors.amber),
                JTDonutSegment(label: "Offres", value: 2, color: JTColors.success)
            ],
            centerLabel: "total",
            diameter: 140,
            lineWidth: 14,
            layout: .belowLegend
        )
    }
    .padding()
    .background(JTColors.appBackground)
}
```

- [ ] **Step 2: Verify the project builds**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -30`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 3: Commit**

```bash
git add JobTracker-iOS/DesignSystem/JTDonutChart.swift
git commit -m "Add belowLegend layout option to JTDonutChart"
```

---

### Task 4: `DashboardAction` + `DashboardActionBuilder` (TDD)

**Files:**
- Create: `JobTracker-iOS/Features/Dashboard/DashboardAction.swift`
- Create: `JobTracker-iOS/Features/Dashboard/DashboardActionBuilder.swift`
- Test: `JobTrackerTests/Features/DashboardActionBuilderTests.swift`

**Interfaces:**
- Produces: `struct DashboardAction { let id: UUID; let iconName: String; let tint: Color; let title: String; let subtitle: String }`
- Produces: `enum DashboardActionBuilder { static func build(applications: [JobApplication], weeklyApplicationsCount: Int, weeklyGoalTarget: Int, now: Date = Date()) -> [DashboardAction] }`
- Consumes: `JobApplication` (`JobTracker-iOS/Models/JobApplication.swift`), `ApplicationStatus` (`.toApply`, `.applied`, `.interview`, `.offer`, `.rejected`), `JTColors.amber` / `.teal` / `.sky` (`JTTheme.swift`)

This task is pure logic with no UI — full TDD.

- [ ] **Step 1: Write the `DashboardAction` model**

Create `JobTracker-iOS/Features/Dashboard/DashboardAction.swift`:

```swift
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
```

- [ ] **Step 2: Write the failing tests**

Create `JobTrackerTests/Features/DashboardActionBuilderTests.swift`:

```swift
import XCTest
@testable import JobTracker

final class DashboardActionBuilderTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)

    private func makeApplication(
        status: ApplicationStatus,
        nextFollowUpAt: Date? = nil,
        companyName: String = "Airbus"
    ) -> JobApplication {
        JobApplication(
            id: UUID(),
            userId: UUID(),
            companyName: companyName,
            jobTitle: "PMO Innovation",
            status: status,
            priority: .medium,
            location: nil,
            contractType: nil,
            salary: nil,
            offerURL: nil,
            appliedAt: nil,
            nextFollowUpAt: nextFollowUpAt,
            notes: nil,
            createdAt: now,
            updatedAt: now
        )
    }

    private func expectedRelativeString(for date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: now)
    }

    func testReturnsEmptyArrayWhenNoConditionsApply() {
        let actions = DashboardActionBuilder.build(
            applications: [],
            weeklyApplicationsCount: 10,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertTrue(actions.isEmpty)
    }

    func testReturnsFollowUpActionWhenNextFollowUpDateSet() {
        let followUpDate = now.addingTimeInterval(86_400)
        let application = makeApplication(status: .applied, nextFollowUpAt: followUpDate, companyName: "Airbus")

        let actions = DashboardActionBuilder.build(
            applications: [application],
            weeklyApplicationsCount: 10,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertEqual(actions.count, 1)
        XCTAssertEqual(actions[0].iconName, "sparkles")
        XCTAssertEqual(actions[0].title, "Relancer Airbus")
        XCTAssertEqual(actions[0].subtitle, "Relance prévue \(expectedRelativeString(for: followUpDate))")
    }

    func testFollowUpExcludesRejectedAndOfferStatuses() {
        let rejected = makeApplication(status: .rejected, nextFollowUpAt: now.addingTimeInterval(86_400))
        let offer = makeApplication(status: .offer, nextFollowUpAt: now.addingTimeInterval(86_400))

        let actions = DashboardActionBuilder.build(
            applications: [rejected, offer],
            weeklyApplicationsCount: 10,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertTrue(actions.isEmpty)
    }

    func testFollowUpPicksEarliestDate() {
        let later = makeApplication(status: .applied, nextFollowUpAt: now.addingTimeInterval(2 * 86_400), companyName: "Thales")
        let earlier = makeApplication(status: .applied, nextFollowUpAt: now.addingTimeInterval(86_400), companyName: "Airbus")

        let actions = DashboardActionBuilder.build(
            applications: [later, earlier],
            weeklyApplicationsCount: 10,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertEqual(actions.count, 1)
        XCTAssertEqual(actions[0].title, "Relancer Airbus")
    }

    func testReturnsInterviewPrepActionWhenInterviewCountPositive() {
        let application = makeApplication(status: .interview)

        let actions = DashboardActionBuilder.build(
            applications: [application],
            weeklyApplicationsCount: 10,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertEqual(actions.count, 1)
        XCTAssertEqual(actions[0].iconName, "target")
        XCTAssertEqual(actions[0].title, "Préparer un entretien")
        XCTAssertEqual(actions[0].subtitle, "1 entretien en cours")
    }

    func testPluralizesInterviewSubtitleForMultipleInterviews() {
        let applications = [
            makeApplication(status: .interview, companyName: "Airbus"),
            makeApplication(status: .interview, companyName: "Thales")
        ]

        let actions = DashboardActionBuilder.build(
            applications: applications,
            weeklyApplicationsCount: 10,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertEqual(actions.count, 1)
        XCTAssertEqual(actions[0].subtitle, "2 entretiens en cours")
    }

    func testReturnsWeeklyGoalActionWhenBelowTarget() {
        let actions = DashboardActionBuilder.build(
            applications: [],
            weeklyApplicationsCount: 3,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertEqual(actions.count, 1)
        XCTAssertEqual(actions[0].iconName, "paperplane.fill")
        XCTAssertEqual(actions[0].title, "Envoyer une candidature")
        XCTAssertEqual(actions[0].subtitle, "3/10 cette semaine")
    }

    func testCapsAtThreeActionsAndOrdersFollowUpInterviewGoal() {
        let applications = [
            makeApplication(status: .applied, nextFollowUpAt: now.addingTimeInterval(86_400), companyName: "Airbus"),
            makeApplication(status: .interview, companyName: "Thales")
        ]

        let actions = DashboardActionBuilder.build(
            applications: applications,
            weeklyApplicationsCount: 3,
            weeklyGoalTarget: 10,
            now: now
        )

        XCTAssertEqual(actions.count, 3)
        XCTAssertEqual(actions[0].title, "Relancer Airbus")
        XCTAssertEqual(actions[1].title, "Préparer un entretien")
        XCTAssertEqual(actions[2].title, "Envoyer une candidature")
    }
}
```

- [ ] **Step 3: Run the tests to verify they fail**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:JobTrackerTests/DashboardActionBuilderTests 2>&1 | tail -40`
Expected: FAIL — build error, `DashboardActionBuilder` / `DashboardAction` not found.

- [ ] **Step 4: Implement `DashboardActionBuilder`**

Create `JobTracker-iOS/Features/Dashboard/DashboardActionBuilder.swift`:

```swift
import Foundation

/// Builds the Dashboard's ordered list of "Prochaines actions" reminders from
/// the user's applications. Pure function — no I/O, no view-model state — so
/// the three reminder rules (follow-up, interview prep, weekly goal shortfall)
/// can be tested directly without a running view model or network access.
enum DashboardActionBuilder {
    static func build(
        applications: [JobApplication],
        weeklyApplicationsCount: Int,
        weeklyGoalTarget: Int,
        now: Date = Date()
    ) -> [DashboardAction] {
        var actions: [DashboardAction] = []

        if let followUp = nextFollowUpApplication(in: applications), let date = followUp.nextFollowUpAt {
            actions.append(
                DashboardAction(
                    id: UUID(),
                    iconName: "sparkles",
                    tint: JTColors.amber,
                    title: "Relancer \(followUp.companyName)",
                    subtitle: "Relance prévue \(relativeDateFormatter.localizedString(for: date, relativeTo: now))"
                )
            )
        }

        let interviewCount = applications.filter { $0.status == .interview }.count
        if interviewCount > 0 {
            actions.append(
                DashboardAction(
                    id: UUID(),
                    iconName: "target",
                    tint: JTColors.teal,
                    title: "Préparer un entretien",
                    subtitle: interviewCount == 1
                        ? "1 entretien en cours"
                        : "\(interviewCount) entretiens en cours"
                )
            )
        }

        if weeklyApplicationsCount < weeklyGoalTarget {
            actions.append(
                DashboardAction(
                    id: UUID(),
                    iconName: "paperplane.fill",
                    tint: JTColors.sky,
                    title: "Envoyer une candidature",
                    subtitle: "\(weeklyApplicationsCount)/\(weeklyGoalTarget) cette semaine"
                )
            )
        }

        return Array(actions.prefix(3))
    }

    private static func nextFollowUpApplication(in applications: [JobApplication]) -> JobApplication? {
        applications
            .filter { $0.status != .rejected && $0.status != .offer }
            .compactMap { application -> (JobApplication, Date)? in
                guard let date = application.nextFollowUpAt else { return nil }
                return (application, date)
            }
            .sorted { $0.1 < $1.1 }
            .first?
            .0
    }

    private static let relativeDateFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.unitsStyle = .full
        return formatter
    }()
}
```

- [ ] **Step 5: Run the tests to verify they pass**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:JobTrackerTests/DashboardActionBuilderTests 2>&1 | tail -40`
Expected: `** TEST SUCCEEDED **`, all 9 tests passing.

- [ ] **Step 6: Commit**

```bash
git add JobTracker-iOS/Features/Dashboard/DashboardAction.swift JobTracker-iOS/Features/Dashboard/DashboardActionBuilder.swift JobTrackerTests/Features/DashboardActionBuilderTests.swift
git commit -m "Add DashboardAction model and DashboardActionBuilder with tests"
```

---

### Task 5: `DashboardKPIDisplayMode`

**Files:**
- Create: `JobTracker-iOS/Features/Dashboard/DashboardKPIDisplayMode.swift`

**Interfaces:**
- Produces: `enum DashboardKPIDisplayMode: String { case cases, graph }`

- [ ] **Step 1: Create the enum**

Create `JobTracker-iOS/Features/Dashboard/DashboardKPIDisplayMode.swift`:

```swift
import Foundation

/// Which of the two views the Dashboard's "Vue d'ensemble" card shows. Backed by
/// `@AppStorage` in `DashboardView` (key `"dashboard.kpiDisplayMode"`) so the
/// user's choice persists across launches.
enum DashboardKPIDisplayMode: String {
    case cases
    case graph
}
```

- [ ] **Step 2: Verify the project builds**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -30`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 3: Commit**

```bash
git add JobTracker-iOS/Features/Dashboard/DashboardKPIDisplayMode.swift
git commit -m "Add DashboardKPIDisplayMode enum"
```

---

### Task 6: Update `DashboardViewModel`

**Files:**
- Modify: `JobTracker-iOS/Features/Dashboard/DashboardViewModel.swift`

**Interfaces:**
- Consumes: `DashboardActionBuilder.build(applications:weeklyApplicationsCount:weeklyGoalTarget:now:)` (Task 4)
- Produces: `var actions: [DashboardAction]` (replaces `nextActionTitle`, `nextActionSubtitle`, `todayActions`)
- Removes: `nextActionTitle`, `nextActionSubtitle`, `todayActions`, `recentApplications`, `nextFollowUpApplication`, `relativeDateFormatter` (all superseded by `DashboardActionBuilder`)
- Unchanged: `applications`, `state`, `totalCount`, `inProgressCount`, `interviewCount`, `offerCount`, `conversionRate`, `weeklyGoalTarget`, `weeklyApplicationsCount`, `weeklyGoalProgress`, `pipelineCounts`, `load(force:)`

No new test file for this task — the logic it now delegates to is already covered by `DashboardActionBuilderTests` (Task 4), and the unchanged computed properties already have no test coverage today (out of scope to add retroactively). Verification is a build.

- [ ] **Step 1: Replace the view model's action-related surface**

Replace the full contents of `JobTracker-iOS/Features/Dashboard/DashboardViewModel.swift` with:

```swift
import Foundation

@Observable
@MainActor
final class DashboardViewModel {
    enum LoadState: Equatable {
        case loading
        case loaded
        case error(String)
    }

    private(set) var applications: [JobApplication] = []
    private(set) var state: LoadState = .loading
    private var hasLoaded = false

    var totalCount: Int { applications.count }

    var inProgressCount: Int {
        applications.filter { $0.status == .applied || $0.status == .interview }.count
    }

    var interviewCount: Int {
        applications.filter { $0.status == .interview }.count
    }

    var offerCount: Int {
        applications.filter { $0.status == .offer }.count
    }

    var conversionRate: Int {
        guard totalCount > 0 else { return 0 }
        let advanced = applications.filter { $0.status == .interview || $0.status == .offer }.count
        return Int((Double(advanced) / Double(totalCount) * 100).rounded())
    }

    var weeklyGoalTarget: Int { 10 }

    var weeklyApplicationsCount: Int {
        applications.filter { application in
            guard let appliedAt = application.appliedAt else { return false }
            return Calendar.current.isDate(appliedAt, equalTo: Date(), toGranularity: .weekOfYear)
        }.count
    }

    var weeklyGoalProgress: Double {
        min(Double(weeklyApplicationsCount) / Double(weeklyGoalTarget), 1)
    }

    var pipelineCounts: [(status: ApplicationStatus, count: Int)] {
        ApplicationStatus.allCases.map { status in
            (status, applications.filter { $0.status == status }.count)
        }
    }

    var actions: [DashboardAction] {
        DashboardActionBuilder.build(
            applications: applications,
            weeklyApplicationsCount: weeklyApplicationsCount,
            weeklyGoalTarget: weeklyGoalTarget
        )
    }

    func load(force: Bool = false) async {
        guard force || !hasLoaded else { return }
        if !hasLoaded {
            state = .loading
        }
        do {
            applications = try await ApplicationService.shared.fetchAll()
            state = .loaded
            hasLoaded = true
        } catch {
            state = .error(UserFacingError.message(for: error))
        }
    }
}
```

- [ ] **Step 2: Verify the project builds**

This will fail until Task 7 rewrites `DashboardView` (it currently references the properties just removed). Run:

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -40`
Expected: FAIL — `DashboardView.swift` errors referencing `nextActionTitle`, `todayActions`, `recentApplications`. This is expected; Task 7 fixes it. Do not commit yet.

- [ ] **Step 3: Commit together with Task 7**

Skip committing here — Task 7's commit will include this file too, so the repository never has a broken intermediate commit. Proceed directly to Task 7.

---

### Task 7: Rewrite `DashboardView`

**Files:**
- Modify: `JobTracker-iOS/Features/Dashboard/DashboardView.swift`

**Interfaces:**
- Consumes: `JTFlatCard` (Task 1), `JTFlatStatTile` (Task 2), `JTDonutChart` + `JTDonutChartLayout.belowLegend` (Task 3), `DashboardAction` (Task 4), `DashboardKPIDisplayMode` (Task 5), `DashboardViewModel.actions` / `.totalCount` / `.inProgressCount` / `.interviewCount` / `.offerCount` / `.pipelineCounts` / `.weeklyGoalTarget` / `.weeklyApplicationsCount` / `.weeklyGoalProgress` (Task 6)
- Produces: nothing consumed elsewhere — `DashboardView` is the tab root, only referenced from `MainTabView` (unchanged call site: `DashboardView()`)

- [ ] **Step 1: Replace the full contents of `DashboardView.swift`**

```swift
import SwiftUI

struct DashboardView: View {
    @State private var viewModel = DashboardViewModel()
    @AppStorage("dashboard.kpiDisplayMode") private var kpiDisplayMode: DashboardKPIDisplayMode = .cases
    @State private var selectedActionIndex = 0

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    var body: some View {
        NavigationStack {
            content
                .background(JTAppBackground())
                .navigationBarTitleDisplayMode(.inline)
                .onAppear { Task { await viewModel.load() } }
                .refreshable { await viewModel.load(force: true) }
                .animation(.snappy(duration: 0.25), value: viewModel.state)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .tint(JTColors.accentCyanDark)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .error(let message):
            JTEmptyState(
                iconName: "exclamationmark.triangle",
                title: "Impossible de charger le tableau de bord",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await viewModel.load(force: true) } }
            )
            .padding(JTSpacing.m)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded:
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: JTLayout.sectionSpacing) {
                    header
                    overviewCard
                    weeklyGoalCard
                    actionsSection
                }
                .padding(.horizontal, JTLayout.screenHorizontalPadding)
                .padding(.top, JTLayout.screenTopPadding)
                .padding(.bottom, JTLayout.contentBottomClearance)
            }
            .transition(.opacity.combined(with: .move(edge: .bottom)))
            .onChange(of: viewModel.actions.count) { _, newCount in
                if selectedActionIndex >= newCount {
                    selectedActionIndex = max(0, newCount - 1)
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: JTSpacing.xs) {
            JTPageHeader(title: "Bonjour Maël 👋")
            Text(Self.dateFormatter.string(from: Date()).capitalized)
                .font(JTTypography.caption)
                .foregroundStyle(JTColors.textSecondary.opacity(0.85))
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Vue d'ensemble

    private var statusSegments: [JTDonutSegment] {
        let counts = Dictionary(uniqueKeysWithValues: viewModel.pipelineCounts.map { ($0.status, $0.count) })
        return [
            JTDonutSegment(label: "En cours", value: counts[.applied] ?? 0, color: JTColors.teal),
            JTDonutSegment(label: "Entretiens", value: counts[.interview] ?? 0, color: JTColors.amber),
            JTDonutSegment(label: "Offres", value: counts[.offer] ?? 0, color: JTColors.success),
            JTDonutSegment(label: "Refusées", value: counts[.rejected] ?? 0, color: JTColors.danger)
        ]
    }

    private var overviewCard: some View {
        JTFlatCard {
            VStack(alignment: .leading, spacing: JTSpacing.m) {
                HStack {
                    Text("Vue d'ensemble")
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.textPrimary)
                    Spacer()
                    KPIDisplayModeToggle(mode: $kpiDisplayMode)
                }

                switch kpiDisplayMode {
                case .cases:
                    kpiGrid
                case .graph:
                    JTDonutChart(
                        segments: statusSegments,
                        centerLabel: "total",
                        diameter: 140,
                        lineWidth: 14,
                        layout: .belowLegend
                    )
                }
            }
        }
    }

    private var kpiGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: JTSpacing.s) {
            JTFlatStatTile(title: "Total", value: "\(viewModel.totalCount)", tint: JTColors.sky.opacity(0.35))
            JTFlatStatTile(title: "En cours", value: "\(viewModel.inProgressCount)", tint: JTColors.statusTint(.applied))
            JTFlatStatTile(title: "Entretiens", value: "\(viewModel.interviewCount)", tint: JTColors.statusTint(.interview))
            JTFlatStatTile(title: "Offres", value: "\(viewModel.offerCount)", tint: JTColors.statusTint(.offer))
        }
    }

    // MARK: Objectif de la semaine

    private var weeklyGoalCard: some View {
        JTFlatCard {
            VStack(alignment: .leading, spacing: JTSpacing.m) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Objectif de la semaine")
                            .font(JTTypography.cardTitle)
                            .foregroundStyle(JTColors.textPrimary)
                        Text("\(viewModel.weeklyApplicationsCount) / \(viewModel.weeklyGoalTarget) candidatures envoyées")
                            .font(JTTypography.caption)
                            .foregroundStyle(JTColors.textSecondary)
                    }
                    Spacer()
                    Text("\(Int((viewModel.weeklyGoalProgress * 100).rounded()))%")
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.accentCyanDark)
                }

                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule().fill(JTColors.sky.opacity(0.35))
                        Capsule()
                            .fill(JTColors.primaryGradient)
                            .frame(width: proxy.size.width * viewModel.weeklyGoalProgress)
                    }
                }
                .frame(height: 12)
            }
        }
    }

    // MARK: Prochaines actions

    private var actionsSection: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            HStack(spacing: JTSpacing.s) {
                Text("Prochaines actions")
                    .font(JTTypography.sectionTitle)
                    .foregroundStyle(JTColors.textPrimary)
                if !viewModel.actions.isEmpty {
                    Text("\(viewModel.actions.count)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                        .background(JTColors.primaryNavy, in: Circle())
                }
            }

            if viewModel.actions.isEmpty {
                actionCard(
                    DashboardAction(
                        id: UUID(),
                        iconName: "checkmark.circle",
                        tint: JTColors.success,
                        title: "Aucune action en attente",
                        subtitle: "Ton pipeline est à jour."
                    )
                )
            } else {
                TabView(selection: $selectedActionIndex) {
                    ForEach(Array(viewModel.actions.enumerated()), id: \.offset) { index, action in
                        actionCard(action)
                            .tag(index)
                    }
                }
                .frame(height: 100)
                .tabViewStyle(.page(indexDisplayMode: .never))

                if viewModel.actions.count > 1 {
                    HStack(spacing: 5) {
                        ForEach(viewModel.actions.indices, id: \.self) { index in
                            Circle()
                                .fill(index == selectedActionIndex ? JTColors.primaryNavy : JTColors.borderSoft)
                                .frame(width: 6, height: 6)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private func actionCard(_ action: DashboardAction) -> some View {
        JTFlatCard {
            HStack(alignment: .top, spacing: JTSpacing.m) {
                ZStack {
                    RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous)
                        .fill(action.tint)
                    Image(systemName: action.iconName)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .frame(width: 42, height: 42)

                VStack(alignment: .leading, spacing: JTSpacing.xs) {
                    Text(action.title)
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.textPrimary)
                    Text(action.subtitle)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                }
                Spacer()
            }
        }
    }
}

/// Small pill-shaped segmented control toggling the "Vue d'ensemble" card
/// between its Cases and Graph display modes.
private struct KPIDisplayModeToggle: View {
    @Binding var mode: DashboardKPIDisplayMode

    var body: some View {
        HStack(spacing: 2) {
            modeButton(.cases, label: "Cases")
            modeButton(.graph, label: "Graph")
        }
        .padding(3)
        .background(JTColors.sky.opacity(0.25), in: Capsule())
    }

    private func modeButton(_ value: DashboardKPIDisplayMode, label: String) -> some View {
        Button {
            withAnimation(.snappy(duration: 0.2)) { mode = value }
        } label: {
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(mode == value ? .white : JTColors.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(mode == value ? JTColors.primaryNavy : Color.clear, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    DashboardView()
}
```

- [ ] **Step 2: Verify the project builds**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -40`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 3: Run the full test suite**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -60`
Expected: `** TEST SUCCEEDED **` — confirms this change didn't break any pre-existing test (`JTColorsTests`, `NewApplicationViewModelTests`, model tests) alongside the new `DashboardActionBuilderTests`.

- [ ] **Step 4: Commit**

```bash
git add JobTracker-iOS/Features/Dashboard/DashboardViewModel.swift JobTracker-iOS/Features/Dashboard/DashboardView.swift
git commit -m "Redesign Dashboard: condense to 4 sections, flat cards, KPI toggle, actions carousel"
```

---

### Task 8: Manual verification in Simulator

**Files:** none (manual QA pass — no code changes)

- [ ] **Step 1: Boot the simulator and run the app**

```bash
xcrun simctl boot "iPhone 17" 2>/dev/null || true
open -a Simulator
xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -derivedDataPath build/manual-run build 2>&1 | tail -20
xcrun simctl install "iPhone 17" "build/manual-run/Build/Products/Debug-iphonesimulator/JobTracker.app"
xcrun simctl launch "iPhone 17" $(plutil -extract CFBundleIdentifier raw "build/manual-run/Build/Products/Debug-iphonesimulator/JobTracker.app/Info.plist")
```

- [ ] **Step 2: Verify the redesigned Dashboard manually**

On the Accueil tab, confirm:
- No "Voici le suivi de tes candidatures" subtitle under the greeting.
- "Vue d'ensemble" card shows 4 flat KPI tiles by default (Cases mode).
- Tapping "Graph" switches to the centered donut with a horizontal legend below it; the center total number never overlaps the ring.
- Force-quitting and relaunching the app keeps the last-selected mode (Cases vs Graph) — confirms `@AppStorage` persistence.
- "Objectif de la semaine" appears directly below "Vue d'ensemble", flat-styled (no border, barely-visible shadow).
- "Prochaines actions" appears below the goal card, with a navy count badge next to its title when there's at least one action.
- If there's more than one action (use the app's mock/seeded data, or temporarily add two applications — one with a future `nextFollowUpAt` and one `.interview` — via "Nouvelle candidature" to produce 2 actions), swiping the carousel horizontally pages between full-width cards, and the dot indicator below tracks the current page.
- With zero pending actions, a single "Aucune action en attente" card shows with no badge and no dots.
- "Candidatures récentes" and "À faire aujourd'hui" no longer appear anywhere on the screen.

- [ ] **Step 3: Report results**

No commit for this task — it's verification only. If any check fails, note which one and return to the relevant task above to fix it before considering the plan complete.
