# Five-Color Palette Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Recolor the entire JobTracker iOS app to the five-color palette (`#023047` navy, `#219EBC` teal, `#8ECAE6` sky, `#FFB703` amber, `#FB8500` orange) by changing token *values* in `JTTheme.swift` and migrating every call site off the soon-to-be-deleted pastel tokens — without touching the navbar or any layout/behavior.

**Architecture:** All color tokens live in one enum (`JTColors` in `JobTracker-iOS/DesignSystem/JTTheme.swift`). The work is: (1) protect the navbar by decoupling it from the token that's about to change, (2) add the new palette and rewrite semantic token values while temporarily leaving old pastel tokens in place so the build never breaks, (3) migrate every consumer file off the old tokens one at a time, (4) delete the now-dead tokens and verify nothing references them, (5) manual visual verification (no automated UI tests exist in this project).

**Tech Stack:** SwiftUI, Xcode project `JobTracker.xcodeproj`, scheme `JobTracker`.

## Global Constraints

- Never modify `JobTracker-iOS/DesignSystem/JTBottomTabBar.swift` or `MainTabView.swift` — out of scope per explicit user instruction.
- `JobTracker-iOS/DesignSystem/JTTabBarAppearance.swift` may only be touched to decouple it from the changing token (Task 1) — its rendered output (the navbar's active/inactive tab colors) must stay pixel-identical to today.
- `success` (#16A34A) and `danger` (#DC2626) are the only colors outside the 5-color palette — reserved for status success/failure meaning only.
- No change to `JTSpacing`, `JTTypography`, `JTRadius`, or `JTShadowStyle` values.
- No change to any layout, navigation flow, or business logic — color values and the handful of foreground/background pairings called out below only.
- This project has no automated test target exercising these views (confirmed: `JobTrackerTests` covers models/services, not SwiftUI view styling). Every task's "test" step is therefore a build-success check, run with:
  ```bash
  xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination "generic/platform=iOS Simulator" -quiet
  ```
  Expected: exits 0 with no output. (Confirmed working as a baseline before this plan was written.)

---

## File Structure

| File | Change |
|---|---|
| `JobTracker-iOS/DesignSystem/JTTabBarAppearance.swift` | Decouple from `JTColors.accentCyan` (Task 1) |
| `JobTracker-iOS/DesignSystem/JTTheme.swift` | Add new palette, rewrite semantic token values, rewrite `statusTint`/`statusText`, add `priorityTint` (Task 2); delete dead tokens (Task 12) |
| `JobTracker-iOS/DesignSystem/JTPrimaryButton.swift` | Contrast fix (Task 3) |
| `JobTracker-iOS/Features/Profile/ProfileView.swift` | Contrast fix + tint migration (Task 4) |
| `JobTracker-iOS/Features/Applications/ApplicationDetailView.swift` | Contrast fix + priority/upcoming-date migration (Task 5) |
| `JobTracker-iOS/Features/Dashboard/DashboardView.swift` | Tint migration (Task 6) |
| `JobTracker-iOS/Features/Library/LibraryView.swift` | Tint migration (Task 7) |
| `JobTracker-iOS/DesignSystem/JTEmptyState.swift` | Tint migration (Task 8) |
| `JobTracker-iOS/DesignSystem/JTStatTile.swift`, `JTDonutChart.swift` | Preview-only tint migration (Task 9) |
| `JobTracker-iOS/DesignSystem/JTFilterChip.swift` | Selected-state restyle (Task 10) |
| `JobTracker-iOS/DesignSystem/JTAppBackground.swift` | Flatten to white (Task 11) |

---

### Task 1: Decouple the navbar from `accentCyan`

**Files:**
- Modify: `JobTracker-iOS/DesignSystem/JTTabBarAppearance.swift`

**Interfaces:**
- Produces: nothing new — `JTTabBarAppearance.configure()` keeps its exact signature and call site (`JobTrackerApp.swift:9`).

This must land **before** Task 2 changes `accentCyan`'s value, so the navbar never transiently changes color during this plan's execution.

- [ ] **Step 1: Replace the shared-token read with a literal matching today's exact rendered color**

Current file:
```swift
import SwiftUI
import UIKit

/// Configures the system tab bar once at launch so the active tab icon/label use
/// the exact design-system blue and the inactive ones use `textSecondary`, instead
/// of relying on the system's close-but-not-quite default gray.
enum JTTabBarAppearance {
    static func configure() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()

        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(JTColors.accentCyan)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(JTColors.accentCyan)]
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(JTColors.textSecondary)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(JTColors.textSecondary)]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
```

Replace with:
```swift
import SwiftUI
import UIKit

/// Configures the system tab bar once at launch so the active tab icon/label use
/// the exact design-system blue and the inactive ones use `textSecondary`, instead
/// of relying on the system's close-but-not-quite default gray.
///
/// `activeTint` is a literal, not `JTColors.accentCyan` — the navbar is explicitly
/// out of scope for palette changes, so this is decoupled from the token on purpose.
enum JTTabBarAppearance {
    private static let activeTint = UIColor(red: 0x5B / 255, green: 0x8F / 255, blue: 0xD4 / 255, alpha: 1)

    static func configure() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()

        appearance.stackedLayoutAppearance.selected.iconColor = activeTint
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: activeTint]
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(JTColors.textSecondary)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(JTColors.textSecondary)]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
```

- [ ] **Step 2: Build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination "generic/platform=iOS Simulator" -quiet`
Expected: exits 0, no output.

- [ ] **Step 3: Commit**

```bash
git add JobTracker-iOS/DesignSystem/JTTabBarAppearance.swift
git commit -m "Decouple navbar tint from the palette token about to change"
```

---

### Task 2: Rewrite `JTTheme.swift` color tokens

**Files:**
- Modify: `JobTracker-iOS/DesignSystem/JTTheme.swift` (lines 1-86, the `JTColors` enum only — `JTSpacing` through `JTTypography` below it are untouched)

**Interfaces:**
- Produces: `JTColors.navy`, `.teal`, `.sky`, `.amber`, `.orange` (new raw palette, used directly by Task 10's `JTFilterChip`); `JTColors.priorityTint(_ priority: ApplicationPriority) -> Color` (used by Task 5).
- Old tokens `softBlue`, `mint`, `softPeach`, `lavender`, `peach`, `pastelBlue`, `accent`, `gradientBlueStart`, `gradientBlueEnd` are **left in place with their current values** in this task — they still have live consumers until Tasks 4-11 migrate them. They're deleted in Task 12 once nothing references them.

- [ ] **Step 1: Replace the `JTColors` enum**

Replace lines 7-86 (the entire `enum JTColors { ... }` block) with:

```swift
enum JTColors {
    // MARK: Raw palette
    static let navy = Color(hex: 0x023047)
    static let teal = Color(hex: 0x219EBC)
    static let sky = Color(hex: 0x8ECAE6)
    static let amber = Color(hex: 0xFFB703)
    static let orange = Color(hex: 0xFB8500)

    // MARK: Brand
    static let pastelBlue = Color(hex: 0x5B8FD4)
    static let accentCyan = teal
    static let accentCyanDark = Color(hex: 0x1A7E96)
    static let accent = Color(hex: 0xE9695C)

    static let gradientBlueStart = Color(hex: 0x7BB0E4)
    static let gradientBlueEnd = Color(hex: 0xA8C8E8)
    static let primaryGradient = LinearGradient(
        colors: [navy, teal],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    /// Cool-to-warm gradient used for progress bars that represent a rate or score (e.g. response rate).
    static let responseGradient = LinearGradient(
        colors: [teal, orange],
        startPoint: .leading,
        endPoint: .trailing
    )

    // MARK: App background
    static let appBackground = Color.white

    // MARK: Icon tints (deprecated — being migrated off in Tasks 4-11, deleted in Task 12)
    static let softBlue = Color(hex: 0xE3EEFB)
    static let mint = Color(hex: 0xDDF3E4)
    static let softPeach = Color(hex: 0xFBE4D8)
    static let lavender = Color(hex: 0xECE6FB)
    static let peach = softPeach

    // MARK: Neutrals
    static let primaryNavy = navy
    static let deepNavy = Color(hex: 0x011C2A)
    static let textPrimary = navy
    /// Darkened from an earlier #8A93A5 (~3:1 on white, fails WCAG AA) to meet the
    /// 4.5:1 minimum for normal-size text since this is used for body copy, not just captions.
    static let textSecondary = Color(hex: 0x4F5A72)
    static let borderSoft = Color(hex: 0xE2E8F0)

    // MARK: Surfaces
    static let cardBackground = Color(hex: 0xFFFFFF)
    static let glassFill = Color.white.opacity(0.78)
    static let glassBorder = Color.white.opacity(0.9)
    static let chipBackground = sky.opacity(0.35)

    // MARK: Status
    static let success = Color(hex: 0x16A34A)
    static let warning = amber
    static let danger = Color(hex: 0xDC2626)
    /// Darker red used wherever `danger` appears as text on a light/tinted background
    /// (status badge, error messages) — the base `danger` hue is too light there, below AA.
    static let dangerText = Color(hex: 0xB23B36)

    static func statusTint(_ status: ApplicationStatus) -> Color {
        switch status {
        case .toApply: sky.opacity(0.35)
        case .applied: teal.opacity(0.16)
        case .interview: amber.opacity(0.18)
        case .offer: success.opacity(0.16)
        case .rejected: danger.opacity(0.13)
        }
    }

    static func statusText(_ status: ApplicationStatus) -> Color {
        switch status {
        case .rejected: dangerText
        case .offer: Color(hex: 0x167A52)
        case .interview: Color(hex: 0x9A6400)
        default: textPrimary
        }
    }

    static func priorityTint(_ priority: ApplicationPriority) -> Color {
        switch priority {
        case .low: sky.opacity(0.30)
        case .medium: amber.opacity(0.20)
        case .high: orange.opacity(0.20)
        }
    }
}
```

Note: `pastelBlue`, `accent`, `gradientBlueStart`, `gradientBlueEnd` keep their **old** hex values here (not yet repointed at the new palette) — they still feed `JTAppBackground`'s blobs until Task 11 removes that usage entirely, so repointing them now would partially recolor the background ahead of schedule for no benefit.

- [ ] **Step 2: Build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination "generic/platform=iOS Simulator" -quiet`
Expected: exits 0, no output.

- [ ] **Step 3: Commit**

```bash
git add JobTracker-iOS/DesignSystem/JTTheme.swift
git commit -m "Add five-color palette tokens and rewrite status/priority tint functions"
```

---

### Task 3: Fix `JTPrimaryButton` contrast

**Files:**
- Modify: `JobTracker-iOS/DesignSystem/JTPrimaryButton.swift`

**Interfaces:**
- Consumes: `JTColors.primaryGradient` (now dark navy→teal, from Task 2).

`primaryGradient` is now dark. The button label was `textPrimary` (dark navy) — unreadable on a dark background. Switch to white.

- [ ] **Step 1: Change the label color**

Current (line 11):
```swift
                .foregroundStyle(JTColors.textPrimary)
```

Replace with:
```swift
                .foregroundStyle(Color.white)
```

Full file after the change:
```swift
import SwiftUI

struct JTPrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(JTTypography.cardTitle)
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity, minHeight: 52)
        }
        .background(JTColors.primaryGradient, in: RoundedRectangle(cornerRadius: JTRadius.lg, style: .continuous))
        .jtShadow(.floating)
        .buttonStyle(.jtPressable)
    }
}

#Preview {
    JTPrimaryButton(title: "Ajouter une candidature") {}
        .padding()
}
```

- [ ] **Step 2: Build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination "generic/platform=iOS Simulator" -quiet`
Expected: exits 0, no output.

- [ ] **Step 3: Commit**

```bash
git add JobTracker-iOS/DesignSystem/JTPrimaryButton.swift
git commit -m "Fix JTPrimaryButton text contrast on the now-dark primary gradient"
```

---

### Task 4: Migrate `ProfileView` and fix its avatar contrast

**Files:**
- Modify: `JobTracker-iOS/Features/Profile/ProfileView.swift`

**Interfaces:**
- Consumes: `JTColors.statusTint(_:)`, `JTColors.sky`, `JTColors.teal`, `JTColors.amber`, `JTColors.success` (from Task 2).

Three independent fixes in this file: the avatar's initials text contrast, the 4 stat-tile tints, and the donut-chart segment colors (fixing the "Offres"/"Refusées" mismatches called out in the spec).

- [ ] **Step 1: Fix the avatar initials contrast**

Current (around line 74):
```swift
                ZStack {
                    Circle().fill(JTColors.primaryGradient)
                    Text(initials(for: profile.fullName))
                        .font(.title3.weight(.bold))
                        .foregroundStyle(JTColors.textPrimary)
                }
```

Replace with:
```swift
                ZStack {
                    Circle().fill(JTColors.primaryGradient)
                    Text(initials(for: profile.fullName))
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color.white)
                }
```

- [ ] **Step 2: Migrate the stat-tile tints**

Current (lines 100-103):
```swift
                JTStatTile(title: "Total", value: "\(viewModel.totalApplications)", iconName: "folder.fill", tint: JTColors.softBlue)
                JTStatTile(title: "En cours", value: "\(viewModel.activeApplications)", iconName: "clock.fill", tint: JTColors.mint)
                JTStatTile(title: "Entretiens", value: "\(viewModel.interviewCount)", iconName: "person.2.fill", tint: JTColors.softPeach)
                JTStatTile(title: "Offres", value: "\(viewModel.offerCount)", iconName: "sparkles", tint: JTColors.lavender)
```

Replace with:
```swift
                JTStatTile(title: "Total", value: "\(viewModel.totalApplications)", iconName: "folder.fill", tint: JTColors.sky.opacity(0.35))
                JTStatTile(title: "En cours", value: "\(viewModel.activeApplications)", iconName: "clock.fill", tint: JTColors.statusTint(.applied))
                JTStatTile(title: "Entretiens", value: "\(viewModel.interviewCount)", iconName: "person.2.fill", tint: JTColors.statusTint(.interview))
                JTStatTile(title: "Offres", value: "\(viewModel.offerCount)", iconName: "sparkles", tint: JTColors.statusTint(.offer))
```

- [ ] **Step 3: Migrate the weekly-progress-bar track**

Current (around line 121):
```swift
                            Capsule().fill(JTColors.softBlue)
```

Replace with:
```swift
                            Capsule().fill(JTColors.sky.opacity(0.35))
```

- [ ] **Step 4: Migrate the donut-chart segments**

Current (lines 136-139):
```swift
            JTDonutSegment(label: "En cours", value: counts[.applied] ?? 0, color: JTColors.softBlue),
            JTDonutSegment(label: "Entretiens", value: counts[.interview] ?? 0, color: JTColors.softPeach),
            JTDonutSegment(label: "Offres", value: counts[.offer] ?? 0, color: JTColors.mint),
            JTDonutSegment(label: "Refusées", value: counts[.rejected] ?? 0, color: JTColors.lavender)
```

Replace with:
```swift
            JTDonutSegment(label: "En cours", value: counts[.applied] ?? 0, color: JTColors.teal),
            JTDonutSegment(label: "Entretiens", value: counts[.interview] ?? 0, color: JTColors.amber),
            JTDonutSegment(label: "Offres", value: counts[.offer] ?? 0, color: JTColors.success),
            JTDonutSegment(label: "Refusées", value: counts[.rejected] ?? 0, color: JTColors.danger)
```

- [ ] **Step 5: Build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination "generic/platform=iOS Simulator" -quiet`
Expected: exits 0, no output.

- [ ] **Step 6: Verify no old tokens remain in this file**

Run: `grep -n "JTColors\.\(softBlue\|mint\|softPeach\|lavender\|peach\)" "JobTracker-iOS/Features/Profile/ProfileView.swift"`
Expected: no output (no matches).

- [ ] **Step 7: Commit**

```bash
git add JobTracker-iOS/Features/Profile/ProfileView.swift
git commit -m "Recolor Profile screen to the five-color palette, fix avatar contrast"
```

---

### Task 5: Migrate `ApplicationDetailView` and fix its edit-button contrast

**Files:**
- Modify: `JobTracker-iOS/Features/Applications/ApplicationDetailView.swift`

**Interfaces:**
- Consumes: `JTColors.priorityTint(_:)`, `JTColors.warning` (from Task 2).

- [ ] **Step 1: Fix the edit-button icon contrast**

Current (around line 144-148):
```swift
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(JTColors.textPrimary)
                        .frame(width: 44, height: 44)
                        .background(JTColors.primaryGradient, in: Circle())
                }
```

Replace with:
```swift
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Color.white)
                        .frame(width: 44, height: 44)
                        .background(JTColors.primaryGradient, in: Circle())
                }
```

- [ ] **Step 2: Replace the inline priority switch with `priorityTint`**

Current (around lines 87-93):
```swift
    private var priorityTint: Color {
        switch application.priority {
        case .low: JTColors.softBlue
        case .medium: JTColors.lavender
        case .high: JTColors.softPeach
        }
    }
```

Replace with:
```swift
    private var priorityTint: Color {
        JTColors.priorityTint(application.priority)
    }
```

(The property keeps its name and call site at line 84 — `.background(priorityTint, in: Capsule())` — unchanged.)

- [ ] **Step 3: Migrate the "upcoming" timeline color**

Current (around lines 219-224):
```swift
    private func timelineColor(for status: StepStatus) -> Color {
        switch status {
        case .completed: JTColors.success
        case .inProgress: JTColors.accentCyanDark
        case .upcoming: JTColors.peach
        case .cancelled: JTColors.danger
        }
    }
```

Replace with:
```swift
    private func timelineColor(for status: StepStatus) -> Color {
        switch status {
        case .completed: JTColors.success
        case .inProgress: JTColors.accentCyanDark
        case .upcoming: JTColors.warning
        case .cancelled: JTColors.danger
        }
    }
```

- [ ] **Step 4: Build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination "generic/platform=iOS Simulator" -quiet`
Expected: exits 0, no output.

- [ ] **Step 5: Verify no old tokens remain in this file**

Run: `grep -n "JTColors\.\(softBlue\|mint\|softPeach\|lavender\|peach\)" "JobTracker-iOS/Features/Applications/ApplicationDetailView.swift"`
Expected: no output.

- [ ] **Step 6: Commit**

```bash
git add JobTracker-iOS/Features/Applications/ApplicationDetailView.swift
git commit -m "Recolor Application Detail screen, fix edit-button contrast"
```

---

### Task 6: Migrate `DashboardView`

**Files:**
- Modify: `JobTracker-iOS/Features/Dashboard/DashboardView.swift`

**Interfaces:**
- Consumes: `JTColors.statusTint(_:)`, `JTColors.sky`, `JTColors.teal`, `JTColors.amber`, `JTColors.success`, `JTColors.danger` (from Task 2).

- [ ] **Step 1: Migrate the KPI grid tints**

Current (lines 73-76):
```swift
            JTStatTile(title: "Total", value: "\(viewModel.totalCount)", iconName: "folder.fill", tint: JTColors.softBlue)
            JTStatTile(title: "En cours", value: "\(viewModel.inProgressCount)", iconName: "clock.fill", tint: JTColors.mint)
            JTStatTile(title: "Entretiens", value: "\(viewModel.interviewCount)", iconName: "person.2.fill", tint: JTColors.softPeach)
            JTStatTile(title: "Offres", value: "\(viewModel.offerCount)", iconName: "sparkles", tint: JTColors.lavender)
```

Replace with:
```swift
            JTStatTile(title: "Total", value: "\(viewModel.totalCount)", iconName: "folder.fill", tint: JTColors.sky.opacity(0.35))
            JTStatTile(title: "En cours", value: "\(viewModel.inProgressCount)", iconName: "clock.fill", tint: JTColors.statusTint(.applied))
            JTStatTile(title: "Entretiens", value: "\(viewModel.interviewCount)", iconName: "person.2.fill", tint: JTColors.statusTint(.interview))
            JTStatTile(title: "Offres", value: "\(viewModel.offerCount)", iconName: "sparkles", tint: JTColors.statusTint(.offer))
```

- [ ] **Step 2: Migrate the donut-chart segments**

Current (lines 83-86):
```swift
            JTDonutSegment(label: "En cours", value: counts[.applied] ?? 0, color: JTColors.softBlue),
            JTDonutSegment(label: "Entretiens", value: counts[.interview] ?? 0, color: JTColors.softPeach),
            JTDonutSegment(label: "Offres", value: counts[.offer] ?? 0, color: JTColors.mint),
            JTDonutSegment(label: "Refusées", value: counts[.rejected] ?? 0, color: JTColors.lavender)
```

Replace with:
```swift
            JTDonutSegment(label: "En cours", value: counts[.applied] ?? 0, color: JTColors.teal),
            JTDonutSegment(label: "Entretiens", value: counts[.interview] ?? 0, color: JTColors.amber),
            JTDonutSegment(label: "Offres", value: counts[.offer] ?? 0, color: JTColors.success),
            JTDonutSegment(label: "Refusées", value: counts[.rejected] ?? 0, color: JTColors.danger)
```

- [ ] **Step 3: Migrate the weekly-goal progress-bar track**

Current (around line 119):
```swift
                        Capsule().fill(JTColors.softBlue)
```

Replace with:
```swift
                        Capsule().fill(JTColors.sky.opacity(0.35))
```

- [ ] **Step 4: Migrate the next-action icon circle**

Current (around line 134):
```swift
                    Circle().fill(JTColors.softPeach)
```

Replace with:
```swift
                    Circle().fill(JTColors.amber.opacity(0.18))
```

- [ ] **Step 5: Build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination "generic/platform=iOS Simulator" -quiet`
Expected: exits 0, no output.

- [ ] **Step 6: Verify no old tokens remain in this file**

Run: `grep -n "JTColors\.\(softBlue\|mint\|softPeach\|lavender\|peach\)" "JobTracker-iOS/Features/Dashboard/DashboardView.swift"`
Expected: no output.

- [ ] **Step 7: Commit**

```bash
git add JobTracker-iOS/Features/Dashboard/DashboardView.swift
git commit -m "Recolor Dashboard screen to the five-color palette"
```

---

### Task 7: Migrate `LibraryView`

**Files:**
- Modify: `JobTracker-iOS/Features/Library/LibraryView.swift`

**Interfaces:**
- Consumes: `JTColors.sky`, `JTColors.success`, `JTColors.amber` (from Task 2).

- [ ] **Step 1: Migrate the summary-row tints**

Current (lines 82-84):
```swift
            summaryStat(value: viewModel.experienceCount, label: "Expériences", tint: JTColors.softBlue, valueColor: JTColors.accentCyanDark)
            summaryStat(value: viewModel.educationCount, label: "Formations", tint: JTColors.mint, valueColor: JTColors.success)
            summaryStat(value: viewModel.skillsCount, label: "Compétences", tint: JTColors.softPeach, valueColor: JTColors.warning)
```

Replace with:
```swift
            summaryStat(value: viewModel.experienceCount, label: "Expériences", tint: JTColors.sky.opacity(0.35), valueColor: JTColors.accentCyanDark)
            summaryStat(value: viewModel.educationCount, label: "Formations", tint: JTColors.success.opacity(0.16), valueColor: JTColors.success)
            summaryStat(value: viewModel.skillsCount, label: "Compétences", tint: JTColors.amber.opacity(0.18), valueColor: JTColors.warning)
```

(`JTColors.chipBackground`, used twice further down this file for the type/skill chip backgrounds, needs no call-site change — its definition already moved to `sky.opacity(0.35)` in Task 2.)

- [ ] **Step 2: Build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination "generic/platform=iOS Simulator" -quiet`
Expected: exits 0, no output.

- [ ] **Step 3: Verify no old tokens remain in this file**

Run: `grep -n "JTColors\.\(softBlue\|mint\|softPeach\|lavender\|peach\)" "JobTracker-iOS/Features/Library/LibraryView.swift"`
Expected: no output.

- [ ] **Step 4: Commit**

```bash
git add JobTracker-iOS/Features/Library/LibraryView.swift
git commit -m "Recolor Library screen to the five-color palette"
```

---

### Task 8: Migrate `JTEmptyState`

**Files:**
- Modify: `JobTracker-iOS/DesignSystem/JTEmptyState.swift`

**Interfaces:**
- Consumes: `JTColors.sky` (from Task 2).

- [ ] **Step 1: Migrate the icon circle tint**

Current (line 13):
```swift
                Circle().fill(JTColors.softBlue)
```

Replace with:
```swift
                Circle().fill(JTColors.sky.opacity(0.35))
```

- [ ] **Step 2: Build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination "generic/platform=iOS Simulator" -quiet`
Expected: exits 0, no output.

- [ ] **Step 3: Commit**

```bash
git add JobTracker-iOS/DesignSystem/JTEmptyState.swift
git commit -m "Recolor JTEmptyState icon tint"
```

---

### Task 9: Migrate preview-only tokens in `JTStatTile` and `JTDonutChart`

**Files:**
- Modify: `JobTracker-iOS/DesignSystem/JTStatTile.swift`
- Modify: `JobTracker-iOS/DesignSystem/JTDonutChart.swift`

**Interfaces:**
- Consumes: `JTColors.sky`, `.teal`, `.amber`, `.success`, `.danger` (from Task 2).

These are `#Preview` blocks only — no production call site — but they still reference tokens being deleted in Task 12, so the build would break without this migration.

- [ ] **Step 1: Update `JTStatTile.swift`'s preview**

Current (lines 45-50):
```swift
#Preview {
    HStack {
        JTStatTile(title: "Total", value: "12", iconName: "folder.fill", tint: JTColors.softBlue)
        JTStatTile(title: "En cours", value: "4", iconName: "clock.fill", tint: JTColors.mint)
    }
    .padding()
    .background(JTColors.appBackground)
}
```

Replace with:
```swift
#Preview {
    HStack {
        JTStatTile(title: "Total", value: "12", iconName: "folder.fill", tint: JTColors.sky.opacity(0.35))
        JTStatTile(title: "En cours", value: "4", iconName: "clock.fill", tint: JTColors.teal.opacity(0.16))
    }
    .padding()
    .background(JTColors.appBackground)
}
```

- [ ] **Step 2: Update `JTDonutChart.swift`'s preview**

Current (lines 98-107):
```swift
#Preview {
    JTGlassCard {
        JTDonutChart(segments: [
            JTDonutSegment(label: "En cours", value: 4, color: JTColors.softBlue),
            JTDonutSegment(label: "Entretiens", value: 3, color: JTColors.softPeach),
            JTDonutSegment(label: "Offres", value: 2, color: JTColors.mint),
            JTDonutSegment(label: "Refusées", value: 3, color: JTColors.lavender)
        ])
    }
    .padding()
    .background(JTColors.appBackground)
}
```

Replace with:
```swift
#Preview {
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
```

- [ ] **Step 3: Build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination "generic/platform=iOS Simulator" -quiet`
Expected: exits 0, no output.

- [ ] **Step 4: Commit**

```bash
git add JobTracker-iOS/DesignSystem/JTStatTile.swift JobTracker-iOS/DesignSystem/JTDonutChart.swift
git commit -m "Recolor JTStatTile and JTDonutChart preview tokens"
```

---

### Task 10: Restyle `JTFilterChip`'s selected state

**Files:**
- Modify: `JobTracker-iOS/DesignSystem/JTFilterChip.swift`

**Interfaces:**
- Consumes: `JTColors.sky`, `JTColors.primaryNavy` (from Task 2).

Per the approved mockup: selected chip becomes a `sky` fill with `navy` text, instead of a solid `teal` fill with white text.

- [ ] **Step 1: Update the chip's background and foreground**

Current:
```swift
struct JTFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(JTTypography.caption.weight(isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? Color.white : JTColors.textSecondary)
                .padding(.horizontal, JTSpacing.m)
                .frame(minHeight: 44)
        }
        .background(isSelected ? JTColors.accentCyan : JTColors.cardBackground, in: Capsule())
        .overlay(Capsule().strokeBorder(isSelected ? Color.clear : JTColors.borderSoft, lineWidth: 1))
        .buttonStyle(.jtPressable)
    }
}
```

Replace with:
```swift
struct JTFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(JTTypography.caption.weight(isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? JTColors.primaryNavy : JTColors.textSecondary)
                .padding(.horizontal, JTSpacing.m)
                .frame(minHeight: 44)
        }
        .background(isSelected ? JTColors.sky : JTColors.cardBackground, in: Capsule())
        .overlay(Capsule().strokeBorder(isSelected ? Color.clear : JTColors.borderSoft, lineWidth: 1))
        .buttonStyle(.jtPressable)
    }
}
```

- [ ] **Step 2: Build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination "generic/platform=iOS Simulator" -quiet`
Expected: exits 0, no output.

- [ ] **Step 3: Commit**

```bash
git add JobTracker-iOS/DesignSystem/JTFilterChip.swift
git commit -m "Restyle JTFilterChip selected state to sky fill with navy text"
```

---

### Task 11: Flatten `JTAppBackground` to solid white

**Files:**
- Modify: `JobTracker-iOS/DesignSystem/JTAppBackground.swift`

**Interfaces:**
- Produces: `JTAppBackground` (a `View`) — same struct name, same zero-argument init, all 8 existing call sites (`LoginView`, `SignUpView`, `LibraryView`, `DashboardView`, `ProfileView`, `ApplicationDetailView`, `NewApplicationView`, `ApplicationsListView`) are unaffected.

This removes the last remaining consumers of `gradientBlueStart`, `accent`, and `softPeach`.

- [ ] **Step 1: Replace the view body**

Current:
```swift
import SwiftUI

/// The app's shared background: a soft cool-to-warm gradient with a few very
/// subtle, heavily blurred color blobs. Used once behind every screen's content
/// — never layer two of these in the same view hierarchy, the blobs would double up.
struct JTAppBackground: View {
    var body: some View {
        ZStack {
            JTColors.appBackground

            blob(JTColors.gradientBlueStart, opacity: 0.18, size: 280)
                .offset(x: -130, y: -280)
            blob(JTColors.accent, opacity: 0.14, size: 240)
                .offset(x: 150, y: -60)
            blob(JTColors.softPeach, opacity: 0.20, size: 300)
                .offset(x: -110, y: 360)
        }
        .ignoresSafeArea()
    }

    private func blob(_ color: Color, opacity: Double, size: CGFloat) -> some View {
        Circle()
            .fill(color.opacity(opacity))
            .frame(width: size, height: size)
            .blur(radius: size * 0.26)
    }
}

#Preview {
    JTAppBackground()
}
```

Replace with:
```swift
import SwiftUI

/// The app's shared background: solid white. Used once behind every screen's
/// content — never layer two of these in the same view hierarchy.
struct JTAppBackground: View {
    var body: some View {
        JTColors.appBackground
            .ignoresSafeArea()
    }
}

#Preview {
    JTAppBackground()
}
```

- [ ] **Step 2: Build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination "generic/platform=iOS Simulator" -quiet`
Expected: exits 0, no output.

- [ ] **Step 3: Commit**

```bash
git add JobTracker-iOS/DesignSystem/JTAppBackground.swift
git commit -m "Flatten JTAppBackground to solid white, drop gradient and color blobs"
```

---

### Task 12: Delete dead tokens from `JTTheme.swift`

**Files:**
- Modify: `JobTracker-iOS/DesignSystem/JTTheme.swift`

**Interfaces:**
- Removes: `JTColors.softBlue`, `.mint`, `.softPeach`, `.lavender`, `.peach`, `.pastelBlue`, `.accent`, `.gradientBlueStart`, `.gradientBlueEnd`.

After Tasks 4-11, nothing in the app references these 9 tokens. Verify that first, then delete them.

- [ ] **Step 1: Verify zero remaining references**

Run:
```bash
grep -rn "JTColors\.\(softBlue\|mint\|softPeach\|lavender\|peach\|pastelBlue\|gradientBlueStart\|gradientBlueEnd\)" JobTracker-iOS --include="*.swift"
grep -rn "JTColors\.accent\b" JobTracker-iOS --include="*.swift"
```
Expected: no output from either command. (The second command is separate because `accent` is a substring of `accentCyan`/`accentCyanDark`; the `\b` word boundary excludes those.)

If either command prints a match, stop and migrate that call site before continuing — it means an earlier task missed something.

- [ ] **Step 2: Delete the dead tokens**

Remove these lines from `JTColors`:
```swift
    static let pastelBlue = Color(hex: 0x5B8FD4)
```
```swift
    static let accent = Color(hex: 0xE9695C)
```
```swift
    static let gradientBlueStart = Color(hex: 0x7BB0E4)
    static let gradientBlueEnd = Color(hex: 0xA8C8E8)
```
```swift
    // MARK: Icon tints (deprecated — being migrated off in Tasks 4-11, deleted in Task 12)
    static let softBlue = Color(hex: 0xE3EEFB)
    static let mint = Color(hex: 0xDDF3E4)
    static let softPeach = Color(hex: 0xFBE4D8)
    static let lavender = Color(hex: 0xECE6FB)
    static let peach = softPeach
```

The `JTColors` enum's `// MARK: Brand` section now reads:
```swift
    // MARK: Brand
    static let accentCyan = teal
    static let accentCyanDark = Color(hex: 0x1A7E96)

    static let primaryGradient = LinearGradient(
        colors: [navy, teal],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    /// Cool-to-warm gradient used for progress bars that represent a rate or score (e.g. response rate).
    static let responseGradient = LinearGradient(
        colors: [teal, orange],
        startPoint: .leading,
        endPoint: .trailing
    )
```

- [ ] **Step 3: Build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination "generic/platform=iOS Simulator" -quiet`
Expected: exits 0, no output. (If this fails with "unresolved identifier," Step 1 missed a call site — find it with the same grep and migrate it before retrying.)

- [ ] **Step 4: Commit**

```bash
git add JobTracker-iOS/DesignSystem/JTTheme.swift
git commit -m "Delete dead pastel-palette tokens now that every call site is migrated"
```

---

### Task 13: Manual verification pass

**Files:** none (verification only)

No automated UI tests exist for this app's visual styling, so this final task is a structured manual check, per the design spec's "Testing / Verification" section.

- [ ] **Step 1: Boot a simulator and run the app**

Use whichever simulator is already booted (check with `xcrun simctl list devices | grep Booted`), or boot one:
```bash
xcrun simctl list devices available | grep iPhone   # pick a device name from this list
xcrun simctl boot "iPhone 17 Pro" 2>/dev/null || true
open -a Simulator
xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -destination "platform=iOS Simulator,name=iPhone 17 Pro" -quiet build
BUNDLE_ID=$(grep -m1 PRODUCT_BUNDLE_IDENTIFIER JobTracker.xcodeproj/project.pbxproj | sed -E 's/.*= (.*);/\1/')
APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData -name 'JobTracker.app' -path '*iphonesimulator*' -print -quit)
xcrun simctl install booted "$APP_PATH"
xcrun simctl launch booted "$BUNDLE_ID"
```

- [ ] **Step 2: Walk through this checklist on-device, screen by screen**

- [ ] Login/SignUp: background is flat white, error text legible (red).
- [ ] Dashboard: KPI tiles tinted (sky/teal/amber/green per status), donut chart segments match each tile's status color, "Prochaine action" card readable, weekly-goal progress bar fill is the navy→teal gradient on a sky track.
- [ ] Applications List: filter chip selected state is sky-filled with navy text; status badges show amber (Entretien)/green (Offre)/red (Refusée) correctly; favorite star and "needs follow-up" date text are amber.
- [ ] Application Detail: priority badge color (sky=low, amber=medium, orange=high); edit (pencil) button is a navy→teal circle with a **white**, clearly visible pencil icon; timeline "upcoming" step is amber.
- [ ] New Application: step indicator fills navy→teal as you progress.
- [ ] Library: 3 summary tiles tinted sky/green/amber; tag chips use the sky-tinted `chipBackground`.
- [ ] Profile: avatar circle is a navy→teal gradient with **white**, clearly visible initials; stat tiles and donut chart match Dashboard's status-color scheme.
- [ ] **Navbar**: switch tabs and confirm the active tab's icon/label color is visually identical to the screenshot taken from `main` before this branch (the exact pastel blue, not navy or teal).

- [ ] **Step 3: Confirm the navbar regression check explicitly**

Don't use `git stash` here — the working tree may already carry unrelated pre-existing uncommitted work from before this plan started, and stashing would mix it in. Instead, diff `JTTabBarAppearance.swift` directly against the commit before Task 1 to confirm the *rendered* color is unchanged even though the *source* changed:

```bash
git log --oneline -- JobTracker-iOS/DesignSystem/JTTabBarAppearance.swift | tail -5
# find the commit hash just before "Decouple navbar tint from the palette token about to change"
git show <hash-before-task-1>:JobTracker-iOS/DesignSystem/JTTabBarAppearance.swift | grep accentCyan
# confirm it read JTColors.accentCyan, and that accentCyan's value *at that commit* was 0x5B8FD4:
git show <hash-before-task-1>:JobTracker-iOS/DesignSystem/JTTheme.swift | grep -A1 "static let pastelBlue\|static let accentCyan ="
```

Then confirm the current `activeTint` literal in `JTTabBarAppearance.swift` is `UIColor(red: 0x5B / 255, green: 0x8F / 255, blue: 0xD4 / 255, alpha: 1)` — the same RGB values. If it matches, the navbar's rendered color is provably unchanged regardless of the source-level refactor. Pair this with the on-device visual check in Step 2's last checklist item.

- [ ] **Step 4: Report back**

No commit for this task — it's verification only. If any checklist item fails, open a follow-up task against the specific file before considering this plan complete.
