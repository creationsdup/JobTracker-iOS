# JobTracker iOS — Premium Visual Redesign

## Context

The iOS app (SwiftUI, MVVM, Supabase-backed) is functionally complete for Dashboard, Applications List/Detail, New Application, Library, and Profile, but visually under-styled compared to the web app's professional SaaS direction (deep navy + cyan, white cards, soft shadows). This redesign is **visual and structural only** — no business logic, models, navigation flow, or backend schema changes except the two minimal additions called out explicitly below (needed to make requested swipe actions and a settings toggle actually functional rather than decorative).

Deployment target stays at **iOS 17.0**. Liquid Glass is approximated everywhere with `.ultraThinMaterial` / `.thinMaterial` / `.regularMaterial` — no `.glassEffect` (iOS 26+) usage, no `#available` branching. This keeps the app on every currently-supported device with no extra code paths.

## Goals

- Replace the current `JTColors` palette with the new premium palette (renamed tokens), updating every call site.
- Extract repeated inline card/badge/stat patterns into shared `DesignSystem` components.
- Build a custom floating glass tab bar with a raised central "Ajouter" button.
- Restyle Dashboard, Applications List, Library, New Application, and Profile screens per the approved sections below.
- Add native swipe actions to application cards, backed by two new `ApplicationService` methods.
- Add a real, persisted Notifications toggle on Profile via one new `ProfileService` method.

## Non-goals

- No Liquid Glass real API usage (`.glassEffect`), no deployment target bump.
- No CV Builder, ATS Analysis, Goals, or Pipeline screen work (out of scope for this pass).
- No job-offer URL scraping/parsing — clipboard paste only, no network fetch of the pasted content.
- No data export functionality, no password-change flow, no "Préférences" persistence — these remain placeholder UI in Profile.
- No "archived" application status — it doesn't exist in the schema; "Archiver" swipe action is implemented as "Refuser" (sets status to `.rejected`).
- No fabricated match/score data on application cards — `JTMatchBadge` is built as a component but not wired in, since no match-score field exists on `JobApplication`.

## Design System Foundation

### JTColors.swift — full replacement

A small `Color(hex:)` initializer is added at `Core/Extensions/Color+Hex.swift` (per CLAUDE.md's `Core/Extensions/` slot, currently empty) to avoid 11 verbose `Color(red:green:blue:)` calls:
```swift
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

```swift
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
}
```

Every existing call site (`JTColors.navyDark`, `.deepBlue`, `.accentBlue`, `.lightBlue`, `.white`, `.background`, `.border`) is renamed to the new tokens across all Views/ViewModels/Components. `.white` is dropped in favor of `Color.white` or `.cardBackground` depending on context (text-on-navy uses `Color.white`; card fills use `.cardBackground`). `.lightBlue` (used for unselected chips/tag backgrounds) is replaced by `.accentCyan.opacity(0.12)`.

### JTTypography.swift — additive

Keep existing 5 styles (`largeTitle`, `sectionTitle`, `cardTitle`, `body`, `caption`). Add:
```swift
static let eyebrow = Font.system(size: 11, weight: .semibold) // for small-caps section labels, used with .textCase(.uppercase) and tracking
```

### New / refactored components (`DesignSystem/`)

| Component | Status | Notes |
|---|---|---|
| `JTCard` | new | Configurable `cornerRadius` (default 24), `.cardBackground` fill, `.borderSoft.opacity(0.6)` 1pt stroke, soft shadow (`primaryNavy.opacity(0.06)`, radius 16, y 6). |
| `JTGlassCard` | refactor | Becomes a thin wrapper around `JTCard` with radius 20, to avoid breaking existing call sites during rollout; new code uses `JTCard` directly. |
| `JTStatCard` | new | Navy-filled stat tile, extracted from Dashboard's `KPICard` and Library's `summaryStat`. Params: icon, value, title, `isFullWidth: Bool` for the conversion-rate variant. |
| `JTApplicationCard` | new (extracted) | Pulled out of `ApplicationsListView`'s private `ApplicationCard`, restyled per Section 2. |
| `JTLibraryItemCard` | new (extracted) | Pulled out of `LibraryView`'s private `LibraryItemCard`, restyled with tag overflow (max 3 + "+N"). |
| `JTSearchBar` | replaces `JTSearchField` | Same API (`text: Binding<String>`, `prompt`), `.ultraThinMaterial` background instead of solid white. |
| `JTFilterChip` | replaces `JTChip` | Same API, glass capsule unselected state, `.accentCyan` filled selected state. |
| `JTSectionHeader` | new | Title + optional trailing action, uses `.sectionTitle` font. |
| `JTStatusBadge` | new (extracted) | Pulled out of the inline `statusBadge`/`statusColor` logic in `ApplicationsListView`. |
| `JTPrimaryButton` | restyle | Same API, `.accentCyan` fill → `.primaryNavy` for primary actions per new hierarchy (primary CTA = navy, not cyan). |
| `JTSecondaryButton` | new | Outline style, `.borderSoft` stroke, `.textPrimary` label. |
| `JTGlassButton` | new | `.ultraThinMaterial` circular/capsule button, used for floating actions (e.g. Library's add button). |
| `JTEmptyState` | restyle only | Same API. |
| `JTMatchBadge` | new, unused | Built for future ATS-confidence wiring; not called from any screen this round. |
| `JTBottomTabBar` | new | See Tab Bar section below. |

`JTSpacing` unchanged.

## Tab Bar

- `MainTabView` keeps `TabView(selection:)` for paging/state (preserves the existing `NewApplicationView(onSaved:)` wiring), but adds `.toolbar(.hidden, for: .tabBar)` and overlays a custom `JTBottomTabBar` bound to the same `selectedTab`.
- `JTBottomTabBar`: capsule container, `.ultraThinMaterial` background, floats with horizontal margin and bottom margin above the home indicator (not flush to the edge).
- Active tab: icon + label sit inside a small `.accentCyan.opacity(0.12)` capsule.
- "Ajouter" (center) tab: a separate circular button, `.primaryNavy` fill, white plus icon, raised ~8pt above the bar's top edge via negative offset, with its own shadow.
- Every scrollable screen (Dashboard, Applications List, Library, Profile) gets bottom content padding (or `.safeAreaInset(.bottom)`) sized to the floating bar's height + margin so the last card is never covered.

## Screens

### Dashboard
- Header: greeting + date (left), compact circular "+" button (right) that sets `selectedTab` to the Ajouter tab — requires threading a tab-selection callback/binding from `MainTabView` into `DashboardView`.
- Stats: 2-column grid of `JTStatCard` (navy) for Candidatures / En cours / Entretiens / Offres; conversion rate as one full-width `JTStatCard` below.
- New "Prochaine meilleure action" white `JTCard`: `DashboardViewModel` gains a computed `nextBestAction: (application: JobApplication, reason: String)?` — picks the most overdue `nextFollowUpAt`, falling back to the oldest `.toApply` entry if none are overdue, falling back to nil (card hidden) if there's no data to act on.
- Pipeline: restyle existing status-count row into one denser white `JTCard`.
- New "Activité récente": 3 most-recently-`updatedAt` applications, compact rows (logo via `CompanyLogoView`, company, status badge, relative date string).

### Applications List
- `JTSearchBar` + `JTFilterChip` row replace current components (same bindings).
- `JTApplicationCard`: logo top-left, status badge top-right, priority shown as small inline text (not a full badge) next to location icon, tighter vertical padding than today.
- `.swipeActions`:
  - Modifier (blue) → `NavigationLink`-equivalent push to `ApplicationDetailView`.
  - Refuser (danger) → `ApplicationService.update(_:)` sets `status = .rejected`; optimistic update in `ApplicationsViewModel.applications`, revert + surface error on failure.
  - Supprimer (destructive role, confirmation `.alert`) → `ApplicationService.delete(id:)`, removes from `applications` on success.
- New `ApplicationService` methods:
  ```swift
  func update(_ application: JobApplication) async throws -> JobApplication {
      try await table.update(application).eq("id", value: application.id).select().single().execute().value
  }
  func delete(id: UUID) async throws {
      try await table.delete().eq("id", value: id).execute()
  }
  ```

### Library
- Summary row: 3 `JTStatCard`s bound to `LibraryViewModel`'s existing `experienceCount`, `educationCount`, and `skillsCount` (already computed from `items` — `skillsCount` is the unique set of skill tags across all library items, no new fetch needed).
- Filter chips: existing `LibraryItemType` cases unchanged (Tout, Expérience professionnelle, Bénévolat, Formation, Projet, Autre).
- `JTLibraryItemCard`: tags capped to 3 + "+N" overflow chip instead of unbounded horizontal scroll.
- Bottom padding for floating tab bar.
- Small `JTGlassButton` floating add action in the corner; wired to whatever add-entry entry point exists today (if none exists yet, it's a visible but inert placeholder — no new screen built in this pass).

### New Application
- Step labels become "Informations principales" / "Détails de l'offre" / "Analyse / validation".
- Step 1: visible field labels above inputs (not placeholder-only), light leading icons per field, border tints `.danger` on a required-but-empty field after the user leaves it (local `@State` per field tracking "touched").
- "Coller depuis le presse-papiers" button next to the offer-URL field: reads `UIPasteboard.general.string`; if it parses as a URL, fills `viewModel.offerURL`. No network request.
- Step 3 ("Analyse / validation") becomes a read-only summary of steps 1-2 (company, title, status, location, contract, priority, follow-up date) above the existing Notes editor.
- Sticky footer buttons restyled with `JTPrimaryButton`/`JTSecondaryButton`, same enable/disable logic as today.

### Profile
- Header card restyled (avatar, name, email), same data.
- Sectioned `JTCard` list replaces the single `infoSection`:
  - **Notifications**: `Toggle` bound to `remindersEnabled`, calls new `ProfileService.update(_:)` on change (optimistic, revert on failure).
  - **Préférences**: visual rows (language, reminder threshold) — tapping shows a "Bientôt disponible" alert/toast, no persistence.
  - **Données et export**: visual row, same placeholder treatment.
  - **Sécurité**: existing "Se déconnecter" action + a placeholder "Changer le mot de passe" row (same toast treatment).
- New `ProfileService` method:
  ```swift
  func update(_ profile: UserProfile) async throws -> UserProfile {
      try await table.update(profile).eq("id", value: profile.id).select().single().execute().value
  }
  ```

## Testing / Verification

- Build succeeds (`xcodebuild build` or Xcode build) with no warnings introduced by the color/component rename.
- Manual pass on iPhone simulator (Pro-size, to check Dynamic Island clearance) for each of the 5 screens: confirm bottom content isn't covered by the floating tab bar, confirm swipe actions on Applications List actually mutate and persist (refresh to confirm), confirm Notifications toggle persists across app relaunch, confirm New Application clipboard-paste fills the URL field when clipboard contains a URL.
- No automated test suite currently exists in this codebase for these views — verification is manual/visual per CLAUDE.md's existing phase structure.
