# JobTracker iOS Premium Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Restyle JobTracker iOS to a premium SaaS-aligned visual language (new navy/cyan palette, glass-material components, floating tab bar) across Dashboard, Applications List, Library, New Application, and Profile, without changing navigation flow or data models except two minimal service-method additions needed for real swipe actions and a persisted notification toggle.

**Architecture:** SwiftUI + MVVM, unchanged. New/renamed components live in `DesignSystem/`. Two new `ApplicationService` methods (`update`, `delete`) and one new `ProfileService` method (`update`) are added to support swipe actions and the Notifications toggle. No new screens, no new navigation destinations beyond what already exists.

**Tech Stack:** SwiftUI, Swift 5, Supabase (`supabase-swift`), iOS 17.0 deployment target.

## Global Constraints

- Deployment target stays at iOS 17.0 — no `.glassEffect` (iOS 26+) API usage. All "glass" surfaces use `.ultraThinMaterial` / `.thinMaterial`.
- French UI strings throughout (matches existing app).
- `JTColors` token names are fully replaced (not just re-valued) per the approved spec — every call site must be updated, no dangling references to old names (`navyDark`, `deepBlue`, `accentBlue`, `lightBlue`, `white`, `background`, `border`).
- No business-logic, model, or navigation changes beyond: `ApplicationService.update`/`.delete`, `ProfileService.update`, and the pure derived properties added to `DashboardViewModel`/`ApplicationsViewModel`/`ProfileViewModel` described below.
- No fabricated data: `JTMatchBadge` is built but not wired into any screen (no match-score field exists on `JobApplication`).
- **Verification command for every task below:**
  ```bash
  xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -destination 'generic/platform=iOS Simulator' build
  ```
  Run from `/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp`. Confirmed working today (`** BUILD SUCCEEDED **`) before this plan was written.
- **Do not touch `JobTrackerTests`.** That target currently fails `build-for-testing` for reasons unrelated to this work — `JTColorsTests.swift`, `JobApplicationTests.swift`, `LibraryItemTests.swift`, and `MockJobApplicationsTests.swift` reference removed APIs (`ApplicationStatus.archived`, an old `JobApplication`/`LibraryItem` initializer shape, a deleted `MockJobApplications` type) from before the app was wired to the real backend. Fixing that is a separate pre-existing-cleanup task, out of scope here. This plan's tasks only ever run `build` (app target), never `test` or `build-for-testing`.
- All file paths below are relative to `JobTracker-iOS/` unless stated otherwise.
- `JTEmptyState.swift` needs **no code changes** in this plan: it only references `JTColors.textSecondary`/`.textPrimary`/`.danger` and `JTTypography.sectionTitle`/`.body` — names that are unchanged by the Task 2 rename — and it already renders `JTPrimaryButton`, which Task 9 restyles. It inherits the new look automatically with zero edits.

---

### Task 1: Add `Color(hex:)` extension

**Files:**
- Create: `Core/Extensions/Color+Hex.swift`

**Interfaces:**
- Produces: `Color.init(hex: UInt32)` — used by every `JTColors` token from Task 2 onward.

- [ ] **Step 1: Create the extension**

```swift
import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
```

- [ ] **Step 2: Build to verify it compiles**

Run the verification command from Global Constraints. Expected: `** BUILD SUCCEEDED **` (the extension is unused so far, but must compile standalone).

- [ ] **Step 3: Commit**

```bash
git add "JobTracker-iOS/Core/Extensions/Color+Hex.swift"
git commit -m "Add Color(hex:) initializer for the new design system palette"
```

---

### Task 2: Replace `JTColors` with the new palette

**Files:**
- Modify: `DesignSystem/JTColors.swift` (full rewrite)

**Interfaces:**
- Consumes: `Color.init(hex:)` from Task 1.
- Produces: `JTColors.primaryNavy`, `.deepNavy`, `.accentCyan`, `.accentCyanDark`, `.appBackground`, `.cardBackground`, `.textPrimary`, `.textSecondary`, `.borderSoft`, `.success`, `.warning`, `.danger`, `.chipBackground` — every later task's color references resolve to these exact names. Old names (`navyDark`, `deepBlue`, `accentBlue`, `lightBlue`, `white`, `background`, `border`) no longer exist after this task, so the app will **not build** again until Task 3 finishes (expected — Task 3 happens immediately after, before any commit-blocking checkpoint other than this task's own commit).

- [ ] **Step 1: Rewrite the file**

```swift
import SwiftUI

enum JTColors {
    static let primaryNavy = Color(hex: 0x003858)
    static let deepNavy = Color(hex: 0x002D45)
    static let accentCyan = Color(hex: 0x018CB7)
    static let accentCyanDark = Color(hex: 0x0F7CA2)
    static let appBackground = Color(hex: 0xF5F9FB)
    static let cardBackground = Color(hex: 0xFFFFFF)
    static let textPrimary = Color(hex: 0x0F172A)
    static let textSecondary = Color(hex: 0x607A89)
    static let borderSoft = Color(hex: 0xD6E1E8)
    static let success = Color(hex: 0x10B981)
    static let warning = Color(hex: 0xF59E0B)
    static let danger = Color(hex: 0xEF4444)
    /// Soft tint used for unselected chips and tag backgrounds (replaces the old solid `lightBlue`).
    static let chipBackground = accentCyan.opacity(0.12)
}
```

- [ ] **Step 2: Confirm the build fails for the expected reason**

Run the verification command. Expected: build fails with multiple "cannot find 'navyDark' / 'accentBlue' / ... in scope" errors across the 14 files that reference old tokens. This confirms the rewrite took effect — do not be alarmed, Task 3 fixes the only files not covered by a later dedicated task.

- [ ] **Step 3: Commit**

```bash
git add "JobTracker-iOS/DesignSystem/JTColors.swift"
git commit -m "Replace JTColors with the new premium palette tokens"
```

(The repo is intentionally left non-building between this commit and the end of Task 3 — both tasks happen in the same work session before any push.)

---

### Task 3: Rename old color tokens in the 5 files not covered by a dedicated component/screen task

**Files:**
- Modify: `App/JobTrackerApp.swift`
- Modify: `Features/Applications/ApplicationDetailView.swift`
- Modify: `Features/Auth/LoginView.swift`
- Modify: `Features/Auth/SignUpView.swift`
- Modify: `Shared/Components/CompanyLogoView.swift`

(Every other file referencing old tokens — `JTChip`, `JTGlassCard`, `JTPrimaryButton`, `JTSearchField`, `ApplicationsListView`, `DashboardView`, `LibraryView`, `NewApplicationView`, `ProfileView` — gets rewritten wholesale in its own task below, so it is not touched here.)

- [ ] **Step 1: `App/JobTrackerApp.swift`**

Change line 18 from:
```swift
            .tint(JTColors.accentBlue)
```
to:
```swift
            .tint(JTColors.accentCyan)
```

- [ ] **Step 2: `Shared/Components/CompanyLogoView.swift`**

Change line 40 from:
```swift
                .foregroundStyle(JTColors.white)
```
to:
```swift
                .foregroundStyle(Color.white)
```

Change line 50 from:
```swift
        let palette: [Color] = [JTColors.accentBlue, JTColors.deepBlue, JTColors.navyDark, JTColors.success, JTColors.warning]
```
to:
```swift
        let palette: [Color] = [JTColors.accentCyan, JTColors.deepNavy, JTColors.primaryNavy, JTColors.success, JTColors.warning]
```

- [ ] **Step 3: `Features/Applications/ApplicationDetailView.swift`**

Change line 27 from:
```swift
        .background(JTColors.background)
```
to:
```swift
        .background(JTColors.appBackground)
```

Change line 105 from:
```swift
                    .fill(JTColors.border)
```
to:
```swift
                    .fill(JTColors.borderSoft)
```

Change line 132 from:
```swift
        case .inProgress: JTColors.accentBlue
```
to:
```swift
        case .inProgress: JTColors.accentCyan
```

- [ ] **Step 4: `Features/Auth/LoginView.swift`**

Change line 58 and line 67 (both `.foregroundStyle(JTColors.accentBlue)`) to `.foregroundStyle(JTColors.accentCyan)`.

Change line 70 from:
```swift
            .background(JTColors.background)
```
to:
```swift
            .background(JTColors.appBackground)
```

- [ ] **Step 5: `Features/Auth/SignUpView.swift`**

Change line 76 from:
```swift
            .background(JTColors.background)
```
to:
```swift
            .background(JTColors.appBackground)
```

- [ ] **Step 6: Build — expect the same error set as Task 2, minus these 5 files**

Run the verification command. Expected: still fails, but remaining errors are now confined to `JTChip.swift`, `JTGlassCard.swift`, `JTPrimaryButton.swift`, `JTSearchField.swift`, `ApplicationsListView.swift`, `DashboardView.swift`, `LibraryView.swift`, `NewApplicationView.swift`, `ProfileView.swift` — exactly the files Tasks 4–18 rewrite. If any other file shows an error, find it and apply the same `oldToken → newToken` mapping before continuing (mapping: `navyDark→primaryNavy`, `deepBlue→deepNavy`, `accentBlue→accentCyan`, `lightBlue→chipBackground`, `white→Color.white`, `background→appBackground`, `border→borderSoft`).

- [ ] **Step 7: Commit**

```bash
git add "JobTracker-iOS/App/JobTrackerApp.swift" "JobTracker-iOS/Features/Applications/ApplicationDetailView.swift" "JobTracker-iOS/Features/Auth/LoginView.swift" "JobTracker-iOS/Features/Auth/SignUpView.swift" "JobTracker-iOS/Shared/Components/CompanyLogoView.swift"
git commit -m "Rename color tokens to the new palette in auth, detail, and shared views"
```

---

### Task 4: `JTCard` + `JTGlassCard` refactor

**Files:**
- Create: `DesignSystem/JTCard.swift`
- Modify: `DesignSystem/JTGlassCard.swift` (becomes a thin wrapper)

**Interfaces:**
- Produces: `JTCard(cornerRadius: CGFloat = 24) { content }` — used by every screen task below. `JTGlassCard { content }` keeps its existing API as a wrapper (`cornerRadius: 20`) so any remaining call site (none after this plan, but kept for safety) still compiles.

- [ ] **Step 1: Create `JTCard`**

```swift
import SwiftUI

struct JTCard<Content: View>: View {
    var cornerRadius: CGFloat = 24
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(JTSpacing.m)
            .background(JTColors.cardBackground, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(JTColors.borderSoft.opacity(0.6), lineWidth: 1)
            )
            .shadow(color: JTColors.primaryNavy.opacity(0.06), radius: 16, x: 0, y: 6)
    }
}

#Preview {
    JTCard {
        Text("Candidature SNCF Voyageurs")
            .font(JTTypography.cardTitle)
    }
    .padding()
    .background(JTColors.appBackground)
}
```

- [ ] **Step 2: Rewrite `JTGlassCard` as a wrapper**

```swift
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
```

- [ ] **Step 3: Build**

Run the verification command. Expected: error count drops (these two files no longer reference old tokens), remaining errors confined to the files listed at the end of Task 3.

- [ ] **Step 4: Commit**

```bash
git add "JobTracker-iOS/DesignSystem/JTCard.swift" "JobTracker-iOS/DesignSystem/JTGlassCard.swift"
git commit -m "Add JTCard and refactor JTGlassCard to wrap it"
```

---

### Task 5: `JTStatCard` + `JTTypography.eyebrow`

**Files:**
- Create: `DesignSystem/JTStatCard.swift`
- Modify: `DesignSystem/JTTypography.swift` (add one line)

**Interfaces:**
- Consumes: `JTColors.primaryNavy`, `JTTypography.largeTitle/cardTitle`.
- Produces: `JTTypography.eyebrow: Font`; `JTStatCard(title:value:iconName:isFullWidth:isCompact:)` — used by Dashboard (Task 15, `isCompact: false`) and Library (Task 16, `isCompact: true`).

- [ ] **Step 1: Add the eyebrow font**

In `DesignSystem/JTTypography.swift`, add this line inside the `enum JTTypography`, after `caption`:
```swift
    static let eyebrow = Font.system(size: 11, weight: .semibold)
```

- [ ] **Step 2: Create `JTStatCard`**

```swift
import SwiftUI

struct JTStatCard: View {
    let title: String
    let value: String
    let iconName: String
    var isFullWidth: Bool = false
    var isCompact: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: isCompact ? JTSpacing.xs : JTSpacing.s) {
            ZStack {
                Circle().fill(Color.white.opacity(0.15))
                Image(systemName: iconName)
                    .font(.system(size: isCompact ? 12 : 14))
                    .foregroundStyle(Color.white)
            }
            .frame(width: isCompact ? 24 : 32, height: isCompact ? 24 : 32)

            Text(value)
                .font(isCompact ? JTTypography.cardTitle : JTTypography.largeTitle)
                .foregroundStyle(Color.white)

            Text(title)
                .font(JTTypography.eyebrow)
                .textCase(.uppercase)
                .tracking(0.6)
                .foregroundStyle(Color.white.opacity(0.8))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(isCompact ? JTSpacing.s : JTSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(JTColors.primaryNavy, in: RoundedRectangle(cornerRadius: isCompact ? 18 : 24, style: .continuous))
    }
}

#Preview {
    HStack {
        JTStatCard(title: "Candidatures", value: "12", iconName: "paperplane.fill")
        JTStatCard(title: "Entretiens", value: "3", iconName: "person.2.fill")
    }
    .padding()
}
```

- [ ] **Step 3: Build**

Run the verification command. Expected: same error set as end of Task 4 (this is new, unreferenced code so far).

- [ ] **Step 4: Commit**

```bash
git add "JobTracker-iOS/DesignSystem/JTStatCard.swift" "JobTracker-iOS/DesignSystem/JTTypography.swift"
git commit -m "Add JTStatCard component and eyebrow typography style"
```

---

### Task 6: `JTSearchBar` (replaces `JTSearchField`)

**Files:**
- Create: `DesignSystem/JTSearchBar.swift`
- Delete: `DesignSystem/JTSearchField.swift`

**Interfaces:**
- Produces: `JTSearchBar(text: Binding<String>, prompt: String = "Rechercher")` — same API shape as the old `JTSearchField`, used by Applications List (Task 14) and Library (Task 16).

- [ ] **Step 1: Create `JTSearchBar.swift`**

```swift
import SwiftUI

struct JTSearchBar: View {
    @Binding var text: String
    var prompt: String = "Rechercher"

    var body: some View {
        HStack(spacing: JTSpacing.s) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(JTColors.textSecondary)
            TextField(prompt, text: $text)
                .foregroundStyle(JTColors.textPrimary)
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(JTColors.textSecondary)
                }
            }
        }
        .padding(.horizontal, JTSpacing.m)
        .frame(height: 44)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(JTColors.borderSoft.opacity(0.6), lineWidth: 1)
        )
    }
}

#Preview {
    JTSearchBar(text: .constant(""), prompt: "Rechercher une entreprise, un poste")
        .padding()
        .background(JTColors.appBackground)
}
```

- [ ] **Step 2: Delete the old file**

```bash
git rm "JobTracker-iOS/DesignSystem/JTSearchField.swift"
```

- [ ] **Step 3: Build**

Run the verification command. Expected: errors now include "cannot find 'JTSearchField' in scope" at its two call sites (`ApplicationsListView.swift`, `LibraryView.swift`) — both are rewritten in Tasks 14 and 16, so this is expected at this point.

- [ ] **Step 4: Commit**

```bash
git add "JobTracker-iOS/DesignSystem/JTSearchBar.swift"
git commit -m "Replace JTSearchField with glass-styled JTSearchBar"
```

---

### Task 7: `JTFilterChip` (replaces `JTChip`)

**Files:**
- Create: `DesignSystem/JTFilterChip.swift`
- Delete: `DesignSystem/JTChip.swift`

**Interfaces:**
- Produces: `JTFilterChip(title: String, isSelected: Bool, action: () -> Void)` — same API as old `JTChip`, used by Applications List (Task 14), Library (Task 16), and the New Application step indicator stays separate (it uses raw `Capsule()`, not this component).

- [ ] **Step 1: Create `JTFilterChip.swift`**

```swift
import SwiftUI

struct JTFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(JTTypography.caption)
                .foregroundStyle(isSelected ? Color.white : JTColors.textPrimary)
                .padding(.horizontal, JTSpacing.m)
                .frame(minHeight: 44)
        }
        .background(isSelected ? JTColors.accentCyan : .clear, in: Capsule())
        .background(.ultraThinMaterial, in: Capsule())
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack {
        JTFilterChip(title: "Tout", isSelected: true) {}
        JTFilterChip(title: "Entretien", isSelected: false) {}
    }
    .padding()
}
```

- [ ] **Step 2: Delete the old file**

```bash
git rm "JobTracker-iOS/DesignSystem/JTChip.swift"
```

- [ ] **Step 3: Build**

Run the verification command. Expected: errors now include "cannot find 'JTChip' in scope" at its three call sites (`ApplicationsListView.swift`, `LibraryView.swift`, `NewApplicationView.swift` — the latter uses `JTColors` directly for its step capsules, not `JTChip`, so double check; if `NewApplicationView` shows no `JTChip` error, that's expected — it never used the component).

- [ ] **Step 4: Commit**

```bash
git add "JobTracker-iOS/DesignSystem/JTFilterChip.swift"
git commit -m "Replace JTChip with glass-styled JTFilterChip"
```

---

### Task 8: `JTSectionHeader` + `JTStatusBadge`

**Files:**
- Create: `DesignSystem/JTSectionHeader.swift`
- Create: `DesignSystem/JTStatusBadge.swift`

**Interfaces:**
- Produces: `JTSectionHeader(title: String, actionTitle: String? = nil, action: (() -> Void)? = nil)`; `JTStatusBadge(status: ApplicationStatus)` — both used by Dashboard (Task 15) and Applications List (Task 14).

- [ ] **Step 1: Create `JTSectionHeader.swift`**

```swift
import SwiftUI

struct JTSectionHeader: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.accentCyanDark)
            }
        }
    }
}

#Preview {
    JTSectionHeader(title: "Pipeline des candidatures")
}
```

- [ ] **Step 2: Create `JTStatusBadge.swift`**

```swift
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
```

- [ ] **Step 3: Build**

Run the verification command. Expected: same error set as end of Task 7 (new, unreferenced code).

- [ ] **Step 4: Commit**

```bash
git add "JobTracker-iOS/DesignSystem/JTSectionHeader.swift" "JobTracker-iOS/DesignSystem/JTStatusBadge.swift"
git commit -m "Add JTSectionHeader and JTStatusBadge components"
```

---

### Task 9: `JTPrimaryButton` restyle + `JTSecondaryButton` + `JTGlassButton`

**Files:**
- Modify: `DesignSystem/JTPrimaryButton.swift` (fill color changes from cyan to navy)
- Create: `DesignSystem/JTSecondaryButton.swift`
- Create: `DesignSystem/JTGlassButton.swift`

**Interfaces:**
- Produces: `JTPrimaryButton(title:action:)` (same API, navy fill); `JTSecondaryButton(title:action:)`; `JTGlassButton(iconName:action:)` — used by New Application (Task 17, both buttons) and Library (Task 16, `JTGlassButton`).

- [ ] **Step 1: Rewrite `JTPrimaryButton.swift`**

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
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .background(JTColors.primaryNavy, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .buttonStyle(.plain)
    }
}

#Preview {
    JTPrimaryButton(title: "Ajouter une candidature") {}
        .padding()
}
```

- [ ] **Step 2: Create `JTSecondaryButton.swift`**

```swift
import SwiftUI

struct JTSecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(JTTypography.cardTitle)
                .foregroundStyle(JTColors.textPrimary)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .background(JTColors.cardBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(JTColors.borderSoft, lineWidth: 1)
        )
        .buttonStyle(.plain)
    }
}

#Preview {
    JTSecondaryButton(title: "Retour") {}
        .padding()
}
```

- [ ] **Step 3: Create `JTGlassButton.swift`**

```swift
import SwiftUI

struct JTGlassButton: View {
    let iconName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: iconName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(JTColors.primaryNavy)
                .frame(width: 48, height: 48)
                .background(.ultraThinMaterial, in: Circle())
                .overlay(Circle().strokeBorder(JTColors.borderSoft.opacity(0.6), lineWidth: 1))
                .shadow(color: JTColors.primaryNavy.opacity(0.12), radius: 12, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    JTGlassButton(iconName: "plus") {}
        .padding()
        .background(JTColors.appBackground)
}
```

- [ ] **Step 4: Build**

Run the verification command. Expected: error count drops further (`JTPrimaryButton.swift` no longer references old tokens); `JTSecondaryButton`/`JTGlassButton` are new, unreferenced code.

- [ ] **Step 5: Commit**

```bash
git add "JobTracker-iOS/DesignSystem/JTPrimaryButton.swift" "JobTracker-iOS/DesignSystem/JTSecondaryButton.swift" "JobTracker-iOS/DesignSystem/JTGlassButton.swift"
git commit -m "Restyle JTPrimaryButton to navy fill, add JTSecondaryButton and JTGlassButton"
```

---

### Task 10: `JTMatchBadge` (built, unused)

**Files:**
- Create: `DesignSystem/JTMatchBadge.swift`

**Interfaces:**
- Produces: `JTMatchBadge(score: Int)` — not consumed by any screen in this plan. Reserved for future ATS-confidence-score wiring, per spec Non-goals.

- [ ] **Step 1: Create the file**

```swift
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
```

- [ ] **Step 2: Build**

Run the verification command. Expected: same error set as end of Task 9.

- [ ] **Step 3: Commit**

```bash
git add "JobTracker-iOS/DesignSystem/JTMatchBadge.swift"
git commit -m "Add unused JTMatchBadge component for future ATS scoring"
```

---

### Task 11: `JTBottomTabBar` + `MainTabView` wiring

**Files:**
- Create: `DesignSystem/JTBottomTabBar.swift`
- Modify: `DesignSystem/JTSpacing.swift` (add `tabBarClearance` constant)
- Modify: `Features/Main/MainTabView.swift` (full rewrite)

**Interfaces:**
- Produces: `JTSpacing.tabBarClearance: CGFloat`; `JTBottomTabBar(selection: Binding<Int>)`. Every screen task below (14–18) applies `.padding(.bottom, JTSpacing.tabBarClearance)` to its scrollable content so the floating bar never covers the last item.
- Consumes: nothing new from earlier tasks beyond `JTColors`.

- [ ] **Step 1: Add the clearance constant**

In `DesignSystem/JTSpacing.swift`, add inside `enum JTSpacing`:
```swift
    static let tabBarClearance: CGFloat = 110
```

- [ ] **Step 2: Create `JTBottomTabBar.swift`**

```swift
import SwiftUI

struct JTBottomTabBar: View {
    @Binding var selection: Int

    private let items: [(tag: Int, title: String, icon: String)] = [
        (0, "Accueil", "house.fill"),
        (1, "Candidatures", "list.bullet.rectangle.fill"),
        (3, "Bibliothèque", "books.vertical.fill"),
        (4, "Profil", "person.crop.circle.fill"),
    ]

    var body: some View {
        HStack(spacing: 0) {
            tabButton(items[0])
            tabButton(items[1])
            addButton
            tabButton(items[2])
            tabButton(items[3])
        }
        .padding(.horizontal, JTSpacing.s)
        .frame(height: 64)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(JTColors.borderSoft.opacity(0.6), lineWidth: 1))
        .shadow(color: JTColors.primaryNavy.opacity(0.12), radius: 20, x: 0, y: 8)
        .padding(.horizontal, JTSpacing.l)
    }

    private func tabButton(_ item: (tag: Int, title: String, icon: String)) -> some View {
        Button {
            selection = item.tag
        } label: {
            VStack(spacing: 2) {
                Image(systemName: item.icon)
                    .font(.system(size: 18))
                Text(item.title)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(selection == item.tag ? JTColors.accentCyanDark : JTColors.textSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, JTSpacing.s)
            .background(
                selection == item.tag ? JTColors.accentCyan.opacity(0.12) : Color.clear,
                in: Capsule()
            )
        }
        .buttonStyle(.plain)
    }

    private var addButton: some View {
        Button {
            selection = 2
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.white)
                .frame(width: 52, height: 52)
                .background(JTColors.primaryNavy, in: Circle())
                .shadow(color: JTColors.primaryNavy.opacity(0.35), radius: 10, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .offset(y: -10)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        JTColors.appBackground.ignoresSafeArea()
        JTBottomTabBar(selection: .constant(0))
            .padding(.bottom, JTSpacing.m)
    }
}
```

- [ ] **Step 3: Rewrite `MainTabView.swift`**

```swift
import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                DashboardView()
                    .tag(0)

                ApplicationsListView()
                    .tag(1)

                NewApplicationView(onSaved: { selectedTab = 1 })
                    .tag(2)

                LibraryView()
                    .tag(3)

                ProfileView()
                    .tag(4)
            }
            .toolbar(.hidden, for: .tabBar)

            JTBottomTabBar(selection: $selectedTab)
                .padding(.bottom, JTSpacing.s)
        }
    }
}

#Preview {
    MainTabView()
}
```

Note: `DashboardView()` is called with no arguments here — Task 15 adds an `onAddTapped` parameter to `DashboardView` and updates this exact call site to `DashboardView(onAddTapped: { selectedTab = 2 })`. Until Task 15 runs, the header "+" button doesn't exist yet, which is fine — this task only wires the tab bar itself.

- [ ] **Step 4: Build**

Run the verification command. Expected: error count drops (`MainTabView.swift` no longer has `.tabItem`/old references); remaining errors confined to `ApplicationsListView.swift`, `DashboardView.swift`, `LibraryView.swift`, `NewApplicationView.swift`, `ProfileView.swift`.

- [ ] **Step 5: Commit**

```bash
git add "JobTracker-iOS/DesignSystem/JTBottomTabBar.swift" "JobTracker-iOS/DesignSystem/JTSpacing.swift" "JobTracker-iOS/Features/Main/MainTabView.swift"
git commit -m "Add floating JTBottomTabBar and wire it into MainTabView"
```

---

### Task 12: `ApplicationService.update` + `.delete`

**Files:**
- Modify: `Services/ApplicationService.swift`

**Interfaces:**
- Produces: `ApplicationService.shared.update(_ application: JobApplication) async throws -> JobApplication`; `ApplicationService.shared.delete(id: UUID) async throws` — consumed by `ApplicationsViewModel` in Task 14.

- [ ] **Step 1: Add the two methods**

Add to the end of `final class ApplicationService`, after `create(_:)`:

```swift
    func update(_ application: JobApplication) async throws -> JobApplication {
        try await table
            .update(application)
            .eq("id", value: application.id)
            .select()
            .single()
            .execute()
            .value
    }

    func delete(id: UUID) async throws {
        try await table
            .delete()
            .eq("id", value: id)
            .execute()
    }
```

- [ ] **Step 2: Build**

Run the verification command. Expected: same error set as end of Task 11 (this file had no old color tokens to begin with, so no new errors fixed or introduced).

- [ ] **Step 3: Commit**

```bash
git add "JobTracker-iOS/Services/ApplicationService.swift"
git commit -m "Add update and delete methods to ApplicationService for swipe actions"
```

---

### Task 13: `ProfileService.update`

**Files:**
- Modify: `Services/ProfileService.swift`

**Interfaces:**
- Produces: `ProfileService.shared.update(_ profile: UserProfile) async throws -> UserProfile` — consumed by `ProfileViewModel` in Task 18.

- [ ] **Step 1: Add the method**

Add to the end of `final class ProfileService`, after `fetchCurrent()`:

```swift
    func update(_ profile: UserProfile) async throws -> UserProfile {
        try await table
            .update(profile)
            .eq("id", value: profile.id)
            .select()
            .single()
            .execute()
            .value
    }
```

- [ ] **Step 2: Build**

Run the verification command. Expected: same error set as end of Task 12.

- [ ] **Step 3: Commit**

```bash
git add "JobTracker-iOS/Services/ProfileService.swift"
git commit -m "Add update method to ProfileService for the Notifications toggle"
```

---

### Task 14: Applications List redesign — `JTApplicationCard` + native swipe actions

**Files:**
- Create: `Shared/Components/JTApplicationCard.swift`
- Modify: `Features/Applications/ApplicationsViewModel.swift` (add `errorMessage`, `reject(_:)`, `delete(_:)`)
- Modify: `Features/Applications/ApplicationsListView.swift` (full rewrite)

**Interfaces:**
- Consumes: `ApplicationService.shared.update(_:)` / `.delete(id:)` from Task 12; `JTCard`, `JTStatusBadge`, `JTSearchBar`, `JTFilterChip`, `JTSpacing.tabBarClearance`.
- Produces: `JTApplicationCard(application: JobApplication, dateFormatter: DateFormatter)`.

**Important implementation note:** native `.swipeActions(...)` only has an effect on rows inside a `List`. The current screen uses `ScrollView` + `LazyVStack`, which silently ignores `.swipeActions`. This task switches the results section to `List` with `.listStyle(.plain)` and `.scrollContentBackground(.hidden)`, with every row's separator/background hidden via `.listRowSeparator(.hidden)` / `.listRowBackground(Color.clear)` so the visual result is identical to today's card list — the only difference is swipe gestures now actually work.

- [ ] **Step 1: Create `JTApplicationCard.swift`**

```swift
import SwiftUI

struct JTApplicationCard: View {
    let application: JobApplication
    let dateFormatter: DateFormatter

    var body: some View {
        JTCard {
            VStack(alignment: .leading, spacing: JTSpacing.s) {
                HStack(alignment: .top, spacing: JTSpacing.s) {
                    CompanyLogoView(companyName: application.companyName, size: 40)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(application.companyName)
                            .font(JTTypography.cardTitle)
                            .foregroundStyle(JTColors.textPrimary)
                        Text(application.jobTitle)
                            .font(JTTypography.body)
                            .foregroundStyle(JTColors.textSecondary)
                    }
                    Spacer()
                    JTStatusBadge(status: application.status)
                }

                HStack(spacing: JTSpacing.s) {
                    Text(application.priority.displayName)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                    if let location = application.location {
                        Label(location, systemImage: "mappin.and.ellipse")
                            .font(JTTypography.caption)
                            .foregroundStyle(JTColors.textSecondary)
                    }
                }

                if let nextFollowUpAt = application.nextFollowUpAt {
                    Label(
                        "Relance le \(dateFormatter.string(from: nextFollowUpAt))",
                        systemImage: "bell"
                    )
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.warning)
                } else if let appliedAt = application.appliedAt {
                    Text("Candidature envoyée le \(dateFormatter.string(from: appliedAt))")
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                }
            }
        }
    }
}

#Preview {
    JTApplicationCard(
        application: JobApplication(
            id: UUID(),
            userId: UUID(),
            companyName: "SNCF Voyageurs",
            jobTitle: "Chargé de gouvernance de projets innovants",
            status: .interview,
            priority: .high,
            location: "Paris",
            contractType: "CDI",
            salary: nil,
            offerURL: nil,
            appliedAt: Date(),
            nextFollowUpAt: Date(),
            notes: nil,
            createdAt: Date(),
            updatedAt: Date()
        ),
        dateFormatter: {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return formatter
        }()
    )
    .padding()
    .background(JTColors.appBackground)
}
```

- [ ] **Step 2: Add `errorMessage`, `reject(_:)`, `delete(_:)` to `ApplicationsViewModel`**

Add to `final class ApplicationsViewModel`, after `var selectedFilter: ApplicationStatus?`:
```swift
    var errorMessage: String?
```

Add at the end of the class, after `func load()`:
```swift
    func reject(_ application: JobApplication) async {
        guard let index = applications.firstIndex(where: { $0.id == application.id }) else { return }
        let previous = applications[index]
        var updated = previous
        updated.status = .rejected
        applications[index] = updated
        do {
            _ = try await ApplicationService.shared.update(updated)
        } catch {
            applications[index] = previous
            errorMessage = error.localizedDescription
        }
    }

    func delete(_ application: JobApplication) async {
        guard let index = applications.firstIndex(where: { $0.id == application.id }) else { return }
        let removed = applications.remove(at: index)
        do {
            try await ApplicationService.shared.delete(id: removed.id)
        } catch {
            applications.insert(removed, at: index)
            errorMessage = error.localizedDescription
        }
    }
```

Note: `applications` is currently `private(set) var applications: [JobApplication] = []` — these two new methods are members of the same class, so the private setter is accessible to them without any access-level change.

- [ ] **Step 3: Rewrite `ApplicationsListView.swift`**

```swift
import SwiftUI

struct ApplicationsListView: View {
    @State private var viewModel = ApplicationsViewModel()
    @State private var pendingDelete: JobApplication?

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    var body: some View {
        NavigationStack {
            content
                .background(JTColors.appBackground)
                .navigationBarTitleDisplayMode(.inline)
                .onAppear { Task { await viewModel.load() } }
                .refreshable { await viewModel.load() }
                .navigationDestination(for: JobApplication.self) { application in
                    ApplicationDetailView(application: application)
                }
                .alert(
                    "Supprimer cette candidature ?",
                    isPresented: Binding(
                        get: { pendingDelete != nil },
                        set: { isPresented in if !isPresented { pendingDelete = nil } }
                    ),
                    presenting: pendingDelete
                ) { application in
                    Button("Supprimer", role: .destructive) {
                        Task { await viewModel.delete(application) }
                    }
                    Button("Annuler", role: .cancel) {}
                } message: { application in
                    Text("\(application.companyName) — \(application.jobTitle)")
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .error(let message):
            JTEmptyState(
                iconName: "exclamationmark.triangle",
                title: "Impossible de charger les candidatures",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await viewModel.load() } }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded:
            loadedContent
        }
    }

    @ViewBuilder
    private var loadedContent: some View {
        List {
            Text("Candidatures")
                .font(JTTypography.largeTitle)
                .foregroundStyle(JTColors.textPrimary)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: JTSpacing.m, leading: JTSpacing.m, bottom: 0, trailing: JTSpacing.m))

            JTSearchBar(text: $viewModel.searchText, prompt: "Rechercher une entreprise, un poste")
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: JTSpacing.s, leading: JTSpacing.m, bottom: 0, trailing: JTSpacing.m))

            filterChips
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: JTSpacing.s, leading: JTSpacing.m, bottom: 0, trailing: JTSpacing.m))

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.danger)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: JTSpacing.xs, leading: JTSpacing.m, bottom: 0, trailing: JTSpacing.m))
            }

            if viewModel.filteredApplications.isEmpty {
                JTEmptyState(
                    iconName: "tray",
                    title: "Aucune candidature pour le moment",
                    message: "Ajoutez votre première candidature pour commencer votre suivi."
                )
                .frame(maxWidth: .infinity)
                .padding(.top, JTSpacing.xl)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            } else {
                ForEach(viewModel.filteredApplications) { application in
                    NavigationLink(value: application) {
                        JTApplicationCard(application: application, dateFormatter: Self.dateFormatter)
                    }
                    .buttonStyle(.plain)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: JTSpacing.xs, leading: JTSpacing.m, bottom: JTSpacing.xs, trailing: JTSpacing.m))
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            pendingDelete = application
                        } label: {
                            Label("Supprimer", systemImage: "trash")
                        }
                        Button {
                            Task { await viewModel.reject(application) }
                        } label: {
                            Label("Refuser", systemImage: "xmark.circle")
                        }
                        .tint(JTColors.danger)
                    }
                    .swipeActions(edge: .leading) {
                        NavigationLink(value: application) {
                            Label("Modifier", systemImage: "pencil")
                        }
                        .tint(JTColors.accentCyan)
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: JTSpacing.tabBarClearance)
        }
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: JTSpacing.s) {
                JTFilterChip(title: "Tout", isSelected: viewModel.selectedFilter == nil) {
                    viewModel.selectedFilter = nil
                }
                ForEach(ApplicationStatus.allCases) { status in
                    JTFilterChip(title: status.displayName, isSelected: viewModel.selectedFilter == status) {
                        viewModel.selectedFilter = status
                    }
                }
            }
        }
    }
}

#Preview {
    ApplicationsListView()
}
```

- [ ] **Step 4: Build**

Run the verification command. Expected: error count drops further; remaining errors confined to `DashboardView.swift`, `LibraryView.swift`, `NewApplicationView.swift`, `ProfileView.swift`.

- [ ] **Step 5: Manual check in Simulator**

Build and run the app (e.g. via Xcode or `xcrun simctl`/the project's `run` skill) on an iPhone 15 Pro simulator. Navigate to the Candidatures tab. Confirm:
- Cards render with the new navy/cyan styling.
- Swiping a card left reveals "Supprimer" and "Refuser"; swiping right reveals "Modifier".
- Tapping "Refuser" updates the status badge to "Refusée" without a full list reload.
- Tapping "Supprimer" shows the confirmation alert; confirming removes the row.
- Pull-to-refresh still works.

- [ ] **Step 6: Commit**

```bash
git add "JobTracker-iOS/Shared/Components/JTApplicationCard.swift" "JobTracker-iOS/Features/Applications/ApplicationsViewModel.swift" "JobTracker-iOS/Features/Applications/ApplicationsListView.swift"
git commit -m "Redesign Applications List with JTApplicationCard and native swipe actions"
```

---

### Task 15: Dashboard redesign

**Files:**
- Modify: `Features/Dashboard/DashboardViewModel.swift` (add `NextBestAction` struct + `nextBestAction`/`recentActivity` computed properties)
- Modify: `Features/Dashboard/DashboardView.swift` (full rewrite)
- Modify: `Features/Main/MainTabView.swift` (one line: pass `onAddTapped` closure to `DashboardView`)

**Interfaces:**
- Consumes: `JTStatCard`, `JTCard`, `JTSectionHeader`, `JTStatusBadge`, `CompanyLogoView`, `JTSpacing.tabBarClearance`.
- Produces: `DashboardViewModel.NextBestAction { application: JobApplication, reason: String }`; `DashboardViewModel.nextBestAction: NextBestAction?`; `DashboardViewModel.recentActivity: [JobApplication]` (3 most recent by `updatedAt`); `DashboardView(onAddTapped: () -> Void = {})`.

- [ ] **Step 1: Add the two computed properties to `DashboardViewModel`**

Add inside `final class DashboardViewModel`, after `var pipelineCounts: ...`:

```swift
    struct NextBestAction {
        let application: JobApplication
        let reason: String
    }

    var nextBestAction: NextBestAction? {
        let now = Date()
        if let overdue = applications
            .filter { $0.nextFollowUpAt != nil && $0.nextFollowUpAt! <= now }
            .sorted(by: { $0.nextFollowUpAt! < $1.nextFollowUpAt! })
            .first {
            return NextBestAction(application: overdue, reason: "Relance en retard")
        }
        if let oldestToApply = applications
            .filter { $0.status == .toApply }
            .sorted(by: { $0.createdAt < $1.createdAt })
            .first {
            return NextBestAction(application: oldestToApply, reason: "À postuler depuis le plus longtemps")
        }
        return nil
    }

    var recentActivity: [JobApplication] {
        Array(applications.sorted(by: { $0.updatedAt > $1.updatedAt }).prefix(3))
    }
```

- [ ] **Step 2: Rewrite `DashboardView.swift`**

```swift
import SwiftUI

struct DashboardView: View {
    @State private var viewModel = DashboardViewModel()
    var onAddTapped: () -> Void = {}

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    private static let relativeFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    var body: some View {
        NavigationStack {
            content
                .background(JTColors.appBackground)
                .navigationBarTitleDisplayMode(.inline)
                .onAppear { Task { await viewModel.load() } }
                .refreshable { await viewModel.load() }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .error(let message):
            JTEmptyState(
                iconName: "exclamationmark.triangle",
                title: "Impossible de charger le tableau de bord",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await viewModel.load() } }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded:
            ScrollView {
                VStack(alignment: .leading, spacing: JTSpacing.l) {
                    header
                    kpiGrid
                    if let nextBestAction = viewModel.nextBestAction {
                        nextBestActionCard(nextBestAction)
                    }
                    pipelineSection
                    recentActivitySection
                }
                .padding(JTSpacing.m)
                .padding(.bottom, JTSpacing.tabBarClearance)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Bonjour Maël 👋")
                    .font(JTTypography.cardTitle)
                    .foregroundStyle(JTColors.textPrimary)
                Text(Self.dateFormatter.string(from: Date()).capitalized)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.textSecondary)
            }
            Spacer()
            Button(action: onAddTapped) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .frame(width: 36, height: 36)
                    .background(JTColors.primaryNavy, in: Circle())
            }
            .buttonStyle(.plain)
        }
    }

    private var kpiGrid: some View {
        VStack(spacing: JTSpacing.m) {
            HStack(spacing: JTSpacing.m) {
                JTStatCard(title: "Candidatures", value: "\(viewModel.totalCount)", iconName: "paperplane.fill")
                JTStatCard(title: "En cours", value: "\(viewModel.inProgressCount)", iconName: "waveform.path.ecg")
            }
            HStack(spacing: JTSpacing.m) {
                JTStatCard(title: "Entretiens", value: "\(viewModel.interviewCount)", iconName: "person.2.fill")
                JTStatCard(title: "Offres", value: "\(viewModel.offerCount)", iconName: "trophy.fill")
            }
            JTStatCard(
                title: "Taux de conversion",
                value: "\(viewModel.conversionRate)%",
                iconName: "chart.line.uptrend.xyaxis",
                isFullWidth: true
            )
        }
    }

    private func nextBestActionCard(_ action: DashboardViewModel.NextBestAction) -> some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Prochaine meilleure action")
            JTCard {
                HStack(spacing: JTSpacing.m) {
                    CompanyLogoView(companyName: action.application.companyName, size: 44)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(action.application.companyName)
                            .font(JTTypography.cardTitle)
                            .foregroundStyle(JTColors.textPrimary)
                        Text(action.reason)
                            .font(JTTypography.caption)
                            .foregroundStyle(JTColors.textSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(JTColors.textSecondary)
                }
            }
        }
    }

    private var pipelineSection: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Pipeline des candidatures")
            JTCard {
                HStack {
                    ForEach(viewModel.pipelineCounts, id: \.status) { entry in
                        VStack(spacing: JTSpacing.xs) {
                            Text("\(entry.count)")
                                .font(JTTypography.cardTitle)
                                .foregroundStyle(JTColors.textPrimary)
                            Text(entry.status.displayName)
                                .font(JTTypography.caption)
                                .foregroundStyle(JTColors.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }

    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Activité récente")
            if viewModel.recentActivity.isEmpty {
                JTCard {
                    Text("Aucune activité récente.")
                        .font(JTTypography.body)
                        .foregroundStyle(JTColors.textSecondary)
                }
            } else {
                JTCard {
                    VStack(spacing: JTSpacing.m) {
                        ForEach(Array(viewModel.recentActivity.enumerated()), id: \.element.id) { index, application in
                            if index > 0 {
                                Divider().overlay(JTColors.borderSoft)
                            }
                            HStack(spacing: JTSpacing.s) {
                                CompanyLogoView(companyName: application.companyName, size: 32)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(application.companyName)
                                        .font(JTTypography.body)
                                        .foregroundStyle(JTColors.textPrimary)
                                    Text(Self.relativeFormatter.localizedString(for: application.updatedAt, relativeTo: Date()))
                                        .font(JTTypography.caption)
                                        .foregroundStyle(JTColors.textSecondary)
                                }
                                Spacer()
                                JTStatusBadge(status: application.status)
                            }
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    DashboardView()
}
```

- [ ] **Step 3: Update the `MainTabView` call site**

In `Features/Main/MainTabView.swift`, change:
```swift
                DashboardView()
                    .tag(0)
```
to:
```swift
                DashboardView(onAddTapped: { selectedTab = 2 })
                    .tag(0)
```

- [ ] **Step 4: Build**

Run the verification command. Expected: error count drops further; remaining errors confined to `LibraryView.swift`, `NewApplicationView.swift`, `ProfileView.swift`.

- [ ] **Step 5: Manual check in Simulator**

Navigate to the Accueil tab. Confirm: 2-column navy stat grid renders, full-width conversion-rate card below it, "Prochaine meilleure action" card appears when there's an overdue follow-up or a `toApply` entry (hidden otherwise), pipeline row and "Activité récente" (max 3 rows) render, and the header "+" button switches to the Ajouter tab.

- [ ] **Step 6: Commit**

```bash
git add "JobTracker-iOS/Features/Dashboard/DashboardViewModel.swift" "JobTracker-iOS/Features/Dashboard/DashboardView.swift" "JobTracker-iOS/Features/Main/MainTabView.swift"
git commit -m "Redesign Dashboard with stat grid, next best action, and recent activity"
```

---

### Task 16: Library redesign — `JTLibraryItemCard` + tag overflow

**Files:**
- Create: `Shared/Components/JTLibraryItemCard.swift`
- Modify: `Features/Library/LibraryView.swift` (full rewrite)

**Interfaces:**
- Consumes: `JTCard`, `JTStatCard(isCompact: true)`, `JTSearchBar`, `JTFilterChip`, `JTGlassButton`, `JTSpacing.tabBarClearance`; `LibraryViewModel.experienceCount`/`.educationCount`/`.skillsCount` (already exist, unchanged).
- Produces: `JTLibraryItemCard(item: LibraryItem, dateFormatter: DateFormatter)`.

- [ ] **Step 1: Create `JTLibraryItemCard.swift`**

```swift
import SwiftUI

struct JTLibraryItemCard: View {
    let item: LibraryItem
    let dateFormatter: DateFormatter

    private var visibleSkills: [String] { Array(item.skills.prefix(3)) }
    private var overflowCount: Int { max(0, item.skills.count - 3) }

    var body: some View {
        JTCard {
            VStack(alignment: .leading, spacing: JTSpacing.s) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                            .font(JTTypography.cardTitle)
                            .foregroundStyle(JTColors.textPrimary)
                        Text(item.organization)
                            .font(JTTypography.body)
                            .foregroundStyle(JTColors.textSecondary)
                    }
                    Spacer()
                    Text(item.type.displayName)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.accentCyanDark)
                        .padding(.horizontal, JTSpacing.s)
                        .padding(.vertical, 4)
                        .background(JTColors.chipBackground, in: Capsule())
                }

                Text(dateRangeText)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.textSecondary)

                if !item.skills.isEmpty {
                    HStack(spacing: JTSpacing.xs) {
                        ForEach(visibleSkills, id: \.self) { skill in
                            tagView(skill)
                        }
                        if overflowCount > 0 {
                            tagView("+\(overflowCount)")
                        }
                    }
                }
            }
        }
    }

    private func tagView(_ text: String) -> some View {
        Text(text)
            .font(JTTypography.caption)
            .foregroundStyle(JTColors.primaryNavy)
            .padding(.horizontal, JTSpacing.s)
            .padding(.vertical, 4)
            .background(JTColors.chipBackground, in: Capsule())
    }

    private var dateRangeText: String {
        let start = dateFormatter.string(from: item.startDate)
        let end = item.current ? "aujourd'hui" : item.endDate.map(dateFormatter.string) ?? ""
        return end.isEmpty ? start : "\(start) — \(end)"
    }
}

#Preview {
    JTLibraryItemCard(
        item: LibraryItem(
            id: UUID(),
            userId: UUID(),
            type: .work,
            title: "Chef de projet",
            organization: "Airbus",
            location: nil,
            startDate: Date(),
            endDate: nil,
            current: true,
            description: nil,
            skills: ["Gestion de projet", "Agile", "SAP", "Excel"],
            subsection: nil,
            sourceCvId: nil,
            createdAt: Date()
        ),
        dateFormatter: {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM yyyy"
            return formatter
        }()
    )
    .padding()
    .background(JTColors.appBackground)
}
```

- [ ] **Step 2: Rewrite `LibraryView.swift`**

```swift
import SwiftUI

struct LibraryView: View {
    @State private var viewModel = LibraryViewModel()

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    var body: some View {
        NavigationStack {
            content
                .background(JTColors.appBackground)
                .navigationBarTitleDisplayMode(.inline)
                .onAppear { Task { await viewModel.load() } }
                .refreshable { await viewModel.load() }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .error(let message):
            JTEmptyState(
                iconName: "exclamationmark.triangle",
                title: "Impossible de charger la bibliothèque",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await viewModel.load() } }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded:
            ZStack(alignment: .bottomTrailing) {
                loadedContent
                JTGlassButton(iconName: "plus") {}
                    .padding(.trailing, JTSpacing.m)
                    .padding(.bottom, JTSpacing.tabBarClearance)
            }
        }
    }

    @ViewBuilder
    private var loadedContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: JTSpacing.m) {
                Text("Bibliothèque")
                    .font(JTTypography.largeTitle)
                    .foregroundStyle(JTColors.textPrimary)

                summaryRow

                JTSearchBar(text: $viewModel.searchText, prompt: "Rechercher une expérience, une formation")

                filterChips

                if viewModel.filteredItems.isEmpty {
                    JTEmptyState(
                        iconName: "books.vertical",
                        title: "Bibliothèque vide",
                        message: "Importe ton CV ou ajoute une entrée pour commencer."
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.top, JTSpacing.xl)
                } else {
                    LazyVStack(spacing: JTSpacing.m) {
                        ForEach(viewModel.filteredItems) { item in
                            JTLibraryItemCard(item: item, dateFormatter: Self.dateFormatter)
                        }
                    }
                }
            }
            .padding(JTSpacing.m)
            .padding(.bottom, JTSpacing.tabBarClearance)
        }
    }

    private var summaryRow: some View {
        HStack(spacing: JTSpacing.m) {
            JTStatCard(title: "Expériences", value: "\(viewModel.experienceCount)", iconName: "briefcase.fill", isCompact: true)
            JTStatCard(title: "Formations", value: "\(viewModel.educationCount)", iconName: "graduationcap.fill", isCompact: true)
            JTStatCard(title: "Compétences", value: "\(viewModel.skillsCount)", iconName: "star.fill", isCompact: true)
        }
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: JTSpacing.s) {
                JTFilterChip(title: "Tout", isSelected: viewModel.selectedType == nil) {
                    viewModel.selectedType = nil
                }
                ForEach(LibraryItemType.allCases) { type in
                    JTFilterChip(title: type.displayName, isSelected: viewModel.selectedType == type) {
                        viewModel.selectedType = type
                    }
                }
            }
        }
    }
}

#Preview {
    LibraryView()
}
```

Note: the floating `JTGlassButton(iconName: "plus") {}` has an empty action — there is no add-entry screen anywhere in this codebase yet (confirmed: `LibraryService`/`LibraryViewModel` only fetch, no create flow exists). Per spec, this stays a visible but inert placeholder; wiring it up is a future task once an add-entry screen exists, not part of this redesign.

- [ ] **Step 3: Build**

Run the verification command. Expected: error count drops further; remaining errors confined to `NewApplicationView.swift`, `ProfileView.swift`.

- [ ] **Step 4: Manual check in Simulator**

Navigate to the Bibliothèque tab. Confirm: 3 compact navy stat cards render without text wrapping awkwardly, cards show at most 3 tags + a "+N" overflow chip when an item has more than 3 skills, and the floating "+" glass button sits above the tab bar without overlapping it.

- [ ] **Step 5: Commit**

```bash
git add "JobTracker-iOS/Shared/Components/JTLibraryItemCard.swift" "JobTracker-iOS/Features/Library/LibraryView.swift"
git commit -m "Redesign Library with JTLibraryItemCard and compact stat cards"
```

---

### Task 17: New Application redesign — labeled fields, validation, clipboard paste, review step

**Files:**
- Modify: `Features/Applications/NewApplicationView.swift` (full rewrite)

**Interfaces:**
- Consumes: `JTCard`, `JTPrimaryButton`, `JTSecondaryButton`, `JTColors`. No `NewApplicationViewModel` changes — all new state (focus tracking, touched fields) is transient UI state local to the View, not business logic.

- [ ] **Step 1: Rewrite `NewApplicationView.swift`**

```swift
import SwiftUI
import UIKit

struct NewApplicationView: View {
    @State private var viewModel = NewApplicationViewModel()
    var onSaved: (() -> Void)?

    private enum Field: Hashable { case company, jobTitle, offerURL }
    @FocusState private var focusedField: Field?
    @State private var touched: Set<Field> = []

    private static let stepTitles = ["Informations principales", "Détails de l'offre", "Analyse / validation"]

    private static let summaryDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    var body: some View {
        NavigationStack {
            VStack(spacing: JTSpacing.m) {
                stepIndicator

                ScrollView {
                    VStack(alignment: .leading, spacing: JTSpacing.m) {
                        switch viewModel.step {
                        case 0: stepOne
                        case 1: stepTwo
                        default: stepThree
                        }

                        if let errorMessage = viewModel.errorMessage {
                            Text(errorMessage)
                                .font(JTTypography.caption)
                                .foregroundStyle(JTColors.danger)
                        }
                    }
                    .padding(JTSpacing.m)
                }

                footerButtons
                    .padding(.horizontal, JTSpacing.m)
                    .padding(.bottom, JTSpacing.m)
            }
            .background(JTColors.appBackground)
            .navigationTitle("Nouvelle candidature")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: focusedField) { oldValue, _ in
                if let oldValue {
                    touched.insert(oldValue)
                }
            }
        }
    }

    private var stepIndicator: some View {
        HStack(spacing: JTSpacing.s) {
            ForEach(Self.stepTitles.indices, id: \.self) { index in
                Capsule()
                    .fill(index <= viewModel.step ? JTColors.accentCyan : JTColors.chipBackground)
                    .frame(height: 4)
            }
        }
        .padding(.horizontal, JTSpacing.m)
        .padding(.top, JTSpacing.s)
    }

    private var stepOne: some View {
        VStack(alignment: .leading, spacing: JTSpacing.m) {
            Text("Informations principales")
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)

            JTCard {
                VStack(alignment: .leading, spacing: JTSpacing.m) {
                    labeledField(
                        label: "Entreprise",
                        icon: "building.2",
                        field: .company,
                        isRequired: true,
                        isEmpty: viewModel.companyName.isEmpty
                    ) {
                        TextField("Ex: SNCF Voyageurs", text: $viewModel.companyName)
                            .focused($focusedField, equals: .company)
                    }

                    labeledField(
                        label: "Poste",
                        icon: "briefcase",
                        field: .jobTitle,
                        isRequired: true,
                        isEmpty: viewModel.jobTitle.isEmpty
                    ) {
                        TextField("Ex: Chef de projet innovation", text: $viewModel.jobTitle)
                            .focused($focusedField, equals: .jobTitle)
                    }

                    VStack(alignment: .leading, spacing: JTSpacing.xs) {
                        labeledField(
                            label: "Lien de l'offre",
                            icon: "link",
                            field: .offerURL,
                            isRequired: false,
                            isEmpty: viewModel.offerURL.isEmpty
                        ) {
                            TextField("https://...", text: $viewModel.offerURL)
                                .keyboardType(.URL)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .focused($focusedField, equals: .offerURL)
                        }
                        Button {
                            if let clipboardText = UIPasteboard.general.string,
                               URL(string: clipboardText)?.scheme?.hasPrefix("http") == true {
                                viewModel.offerURL = clipboardText
                            }
                        } label: {
                            Label("Coller depuis le presse-papiers", systemImage: "doc.on.clipboard")
                                .font(JTTypography.caption)
                                .foregroundStyle(JTColors.accentCyanDark)
                        }
                        .buttonStyle(.plain)
                    }

                    VStack(alignment: .leading, spacing: JTSpacing.xs) {
                        Text("Statut")
                            .font(JTTypography.caption)
                            .foregroundStyle(JTColors.textSecondary)
                        Picker("Statut", selection: $viewModel.status) {
                            ForEach(ApplicationStatus.allCases) { status in
                                Text(status.displayName).tag(status)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func labeledField<FieldContent: View>(
        label: String,
        icon: String,
        field: Field,
        isRequired: Bool,
        isEmpty: Bool,
        @ViewBuilder content: () -> FieldContent
    ) -> some View {
        VStack(alignment: .leading, spacing: JTSpacing.xs) {
            HStack(spacing: 4) {
                Text(label)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.textSecondary)
                if isRequired {
                    Text("*")
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.danger)
                }
            }
            HStack(spacing: JTSpacing.s) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundStyle(JTColors.textSecondary)
                content()
            }
            .padding(.horizontal, JTSpacing.s)
            .frame(height: 44)
            .background(JTColors.appBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(fieldBorderColor(field, isEmpty: isEmpty), lineWidth: 1)
            )
        }
    }

    private func fieldBorderColor(_ field: Field, isEmpty: Bool) -> Color {
        touched.contains(field) && isEmpty ? JTColors.danger : JTColors.borderSoft
    }

    private var stepTwo: some View {
        VStack(alignment: .leading, spacing: JTSpacing.m) {
            Text("Détails de l'offre")
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)

            JTCard {
                VStack(spacing: JTSpacing.m) {
                    TextField("Localisation", text: $viewModel.location)
                    TextField("Type de contrat", text: $viewModel.contractType)

                    Picker("Priorité", selection: $viewModel.priority) {
                        ForEach(ApplicationPriority.allCases) { priority in
                            Text(priority.displayName).tag(priority)
                        }
                    }
                    .pickerStyle(.segmented)

                    Toggle(
                        "Programmer une relance",
                        isOn: Binding(
                            get: { viewModel.nextFollowUpAt != nil },
                            set: { viewModel.nextFollowUpAt = $0 ? Date() : nil }
                        )
                    )

                    if viewModel.nextFollowUpAt != nil {
                        DatePicker(
                            "Date de relance",
                            selection: Binding(
                                get: { viewModel.nextFollowUpAt ?? Date() },
                                set: { viewModel.nextFollowUpAt = $0 }
                            ),
                            displayedComponents: .date
                        )
                    }
                }
            }
        }
    }

    private var stepThree: some View {
        VStack(alignment: .leading, spacing: JTSpacing.m) {
            Text("Analyse / validation")
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)

            JTCard {
                VStack(alignment: .leading, spacing: JTSpacing.s) {
                    summaryRow(label: "Entreprise", value: viewModel.companyName)
                    summaryRow(label: "Poste", value: viewModel.jobTitle)
                    summaryRow(label: "Statut", value: viewModel.status.displayName)
                    if !viewModel.location.isEmpty {
                        summaryRow(label: "Localisation", value: viewModel.location)
                    }
                    if !viewModel.contractType.isEmpty {
                        summaryRow(label: "Contrat", value: viewModel.contractType)
                    }
                    summaryRow(label: "Priorité", value: viewModel.priority.displayName)
                    if let nextFollowUpAt = viewModel.nextFollowUpAt {
                        summaryRow(label: "Relance", value: Self.summaryDateFormatter.string(from: nextFollowUpAt))
                    }
                }
            }

            Text("Notes")
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)

            JTCard {
                TextEditor(text: $viewModel.notes)
                    .frame(minHeight: 160)
            }
        }
    }

    private func summaryRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(JTTypography.body)
                .foregroundStyle(JTColors.textSecondary)
            Spacer()
            Text(value)
                .font(JTTypography.body)
                .foregroundStyle(JTColors.textPrimary)
                .multilineTextAlignment(.trailing)
        }
    }

    @ViewBuilder
    private var footerButtons: some View {
        HStack(spacing: JTSpacing.m) {
            if viewModel.step > 0 {
                JTSecondaryButton(title: "Retour") { viewModel.step -= 1 }
                    .frame(width: 120)
            }

            if viewModel.step < 2 {
                JTPrimaryButton(title: "Suivant") { viewModel.step += 1 }
                    .disabled(viewModel.step == 0 && !viewModel.canContinueFromStep1)
                    .opacity(viewModel.step == 0 && !viewModel.canContinueFromStep1 ? 0.5 : 1)
            } else {
                JTPrimaryButton(title: viewModel.isSaving ? "Enregistrement…" : "Enregistrer") {
                    Task {
                        if await viewModel.save() {
                            viewModel.reset()
                            onSaved?()
                        }
                    }
                }
                .disabled(viewModel.isSaving)
            }
        }
    }
}

#Preview {
    NewApplicationView()
}
```

- [ ] **Step 2: Build**

Run the verification command. Expected: error count drops further; remaining errors confined to `ProfileView.swift`.

- [ ] **Step 3: Manual check in Simulator**

Navigate to the Ajouter tab. Confirm: step 1 fields show labels above inputs with leading icons, "Entreprise"/"Poste" show a red asterisk, leaving either field empty after focusing it tints its border red, the clipboard-paste button fills the offer-URL field when the clipboard holds an `http(s)://` URL, step 3 is titled "Analyse / validation" and shows a read-only summary above the notes editor, and "Suivant"/"Enregistrer" remain disabled at the right times.

- [ ] **Step 4: Commit**

```bash
git add "JobTracker-iOS/Features/Applications/NewApplicationView.swift"
git commit -m "Redesign New Application flow with labeled fields, validation, and review step"
```

---

### Task 18: Profile redesign — sectioned layout + persisted Notifications toggle

**Files:**
- Modify: `Features/Profile/ProfileViewModel.swift` (add `setRemindersEnabled(_:)`)
- Modify: `Features/Profile/ProfileView.swift` (full rewrite)

**Interfaces:**
- Consumes: `ProfileService.shared.update(_:)` from Task 13; `JTCard`, `JTSectionHeader`.
- Produces: `ProfileViewModel.setRemindersEnabled(_ enabled: Bool) async`.

- [ ] **Step 1: Add `setRemindersEnabled(_:)` to `ProfileViewModel`**

Add at the end of `final class ProfileViewModel`, after `func signOut()`:

```swift
    func setRemindersEnabled(_ enabled: Bool) async {
        guard var updatedProfile = profile else { return }
        let previousValue = updatedProfile.remindersEnabled
        updatedProfile.remindersEnabled = enabled
        profile = updatedProfile
        do {
            _ = try await ProfileService.shared.update(updatedProfile)
        } catch {
            updatedProfile.remindersEnabled = previousValue
            profile = updatedProfile
        }
    }
```

Note: `profile` is `private(set) var profile: UserProfile?` — this method is a member of the same class, so assigning to `profile` here is allowed without any access-level change.

- [ ] **Step 2: Rewrite `ProfileView.swift`**

```swift
import SwiftUI

struct ProfileView: View {
    @State private var viewModel = ProfileViewModel()
    @State private var placeholderAlertMessage: String?

    var body: some View {
        NavigationStack {
            content
                .background(JTColors.appBackground)
                .navigationBarTitleDisplayMode(.inline)
                .task { await viewModel.load() }
                .refreshable { await viewModel.load() }
                .alert(
                    "Bientôt disponible",
                    isPresented: Binding(
                        get: { placeholderAlertMessage != nil },
                        set: { isPresented in if !isPresented { placeholderAlertMessage = nil } }
                    ),
                    presenting: placeholderAlertMessage
                ) { _ in
                    Button("OK") {}
                } message: { message in
                    Text(message)
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .error(let message):
            JTEmptyState(
                iconName: "exclamationmark.triangle",
                title: "Impossible de charger le profil",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await viewModel.load() } }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded:
            if let profile = viewModel.profile {
                loadedContent(profile)
            }
        }
    }

    private func loadedContent(_ profile: UserProfile) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: JTSpacing.l) {
                Text("Profil")
                    .font(JTTypography.largeTitle)
                    .foregroundStyle(JTColors.textPrimary)

                header(profile)
                notificationsSection(profile)
                preferencesSection
                dataExportSection
                securitySection
            }
            .padding(JTSpacing.m)
            .padding(.bottom, JTSpacing.tabBarClearance)
        }
    }

    private func header(_ profile: UserProfile) -> some View {
        JTCard {
            HStack(spacing: JTSpacing.m) {
                ZStack {
                    Circle().fill(JTColors.accentCyan)
                    Text(initials(for: profile.fullName))
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(Color.white)
                }
                .frame(width: 56, height: 56)

                VStack(alignment: .leading, spacing: 2) {
                    Text(profile.fullName.isEmpty ? "Sans nom" : profile.fullName)
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.textPrimary)
                    Text(profile.email)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                    if let title = profile.title, !title.isEmpty {
                        Text(title)
                            .font(JTTypography.caption)
                            .foregroundStyle(JTColors.textSecondary)
                    }
                }
                Spacer()
            }
        }
    }

    private func notificationsSection(_ profile: UserProfile) -> some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Notifications")
            JTCard {
                Toggle(isOn: Binding(
                    get: { profile.remindersEnabled },
                    set: { newValue in Task { await viewModel.setRemindersEnabled(newValue) } }
                )) {
                    Label("Rappels de relance", systemImage: "bell")
                        .font(JTTypography.body)
                        .foregroundStyle(JTColors.textPrimary)
                }
                .tint(JTColors.accentCyan)
            }
        }
    }

    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Préférences")
            JTCard {
                VStack(spacing: JTSpacing.m) {
                    placeholderRow(icon: "globe", text: "Langue de l'application")
                    Divider().overlay(JTColors.borderSoft)
                    placeholderRow(icon: "calendar", text: "Délai de relance par défaut")
                }
            }
        }
    }

    private var dataExportSection: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Données et export")
            JTCard {
                placeholderRow(icon: "square.and.arrow.up", text: "Exporter mes données")
            }
        }
    }

    private var securitySection: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Sécurité")
            JTCard {
                VStack(spacing: JTSpacing.m) {
                    placeholderRow(icon: "lock", text: "Changer le mot de passe")
                    Divider().overlay(JTColors.borderSoft)
                    Button {
                        Task { await viewModel.signOut() }
                    } label: {
                        Label(
                            viewModel.isSigningOut ? "Déconnexion…" : "Se déconnecter",
                            systemImage: "rectangle.portrait.and.arrow.right"
                        )
                        .font(JTTypography.body)
                        .foregroundStyle(JTColors.danger)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    .disabled(viewModel.isSigningOut)
                }
            }
        }
    }

    private func placeholderRow(icon: String, text: String) -> some View {
        Button {
            placeholderAlertMessage = "Cette fonctionnalité arrive prochainement."
        } label: {
            HStack {
                Label(text, systemImage: icon)
                    .font(JTTypography.body)
                    .foregroundStyle(JTColors.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundStyle(JTColors.textSecondary)
            }
        }
        .buttonStyle(.plain)
    }

    private func initials(for fullName: String) -> String {
        let words = fullName.split(separator: " ").prefix(2)
        let letters = words.compactMap(\.first).map(String.init).joined().uppercased()
        return letters.isEmpty ? "?" : letters
    }
}

#Preview {
    ProfileView()
}
```

- [ ] **Step 3: Build**

Run the verification command. Expected: `** BUILD SUCCEEDED **` — this was the last file with old color tokens.

- [ ] **Step 4: Manual check in Simulator**

Navigate to the Profil tab. Confirm: header card, Notifications/Préférences/Données et export/Sécurité sections all render, toggling "Rappels de relance" persists across a pull-to-refresh (re-fetches profile and shows the same state), tapping a Préférences/Données et export/Changer le mot de passe row shows the "Bientôt disponible" alert, and "Se déconnecter" still works.

- [ ] **Step 5: Commit**

```bash
git add "JobTracker-iOS/Features/Profile/ProfileViewModel.swift" "JobTracker-iOS/Features/Profile/ProfileView.swift"
git commit -m "Redesign Profile with sectioned layout and persisted notifications toggle"
```

---

## Final Verification

- [ ] **Step 1: Full clean build**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -destination 'generic/platform=iOS Simulator' clean build
```
Expected: `** BUILD SUCCEEDED **`, zero warnings about unresolved `JTColors` members.

- [ ] **Step 2: Grep sweep for leftover old tokens**

```bash
cd "JobTracker-iOS" && grep -rn "JTColors\.\(navyDark\|deepBlue\|accentBlue\|lightBlue\|white\b\|background\b\|border\b\)" --include="*.swift" .
```
Expected: no output. If anything matches, fix it using the mapping from Task 3 Step 6 before considering this plan complete.

- [ ] **Step 3: Full manual run-through on iPhone 15 Pro simulator**

Launch the app, sign in, and walk all 5 tabs plus the New Application flow per the manual checks already listed in Tasks 14–18. Confirm specifically: the Dynamic Island area is never overlapped by any header, and the floating tab bar never covers the last card on Dashboard, Applications List, Library, or Profile (this is the most common floating-bar regression — check it on every screen, not just one).

- [ ] **Step 4: Final commit (if any cleanup was needed in Steps 1–3)**

Only if Step 2 or Step 3 required fixes:
```bash
git add -A
git commit -m "Fix remaining color token references found during final verification sweep"
```

---

## Known Pre-Existing Issue (Not Fixed By This Plan)

`JobTrackerTests` (4 files: `JobTrackerTests.swift`, `JTColorsTests.swift`, `JobApplicationTests.swift`, `LibraryItemTests.swift`, `MockJobApplicationsTests.swift`) fails `build-for-testing` today, before this plan's changes, because three of those files reference APIs that no longer exist in the current codebase (`ApplicationStatus.archived`, an old `JobApplication`/`LibraryItem` initializer shape with no `userId`, a deleted `MockJobApplications` type). This predates the redesign and is unrelated to it — recommend a separate follow-up plan to either fix these tests to match the current model shapes or delete them if no longer relevant, decided by the user.

