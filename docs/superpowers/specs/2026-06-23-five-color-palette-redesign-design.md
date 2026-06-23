# JobTracker iOS — Five-Color Palette Redesign

## Context

The user supplied a specific 5-color palette (screenshot of a Coolors-style swatch) and asked for a redesign that is "beau, élégant, homogène": `#8ECAE6` (sky), `#219EBC` (teal), `#023047` (navy), `#FFB703` (amber), `#FB8500` (orange).

The current palette lives entirely in `JobTracker-iOS/DesignSystem/JTTheme.swift` (single source of truth for color/spacing/radius/shadow/typography tokens, consolidated from the now-deleted `JTColors.swift`/`JTSpacing.swift`/`JTTypography.swift`). It's a pastel blue/coral scheme (`pastelBlue` 0x5B8FD4, `accent` 0xE9695C, etc.) layered on a soft cool→warm gradient background.

This pass is a **recoloring with targeted visual fixes** — not a structural rework. Token *names* in `JTTheme.swift` stay; their hex values change. Layouts, navigation, and components keep their current shape. While auditing every call site to apply the new palette, several **existing inconsistencies** surfaced (the same status shown in different colors in different places) — fixing those is in scope since it's exactly what "homogène" requires, and the fix is a same-token-different-value change, not a redesign of the affected components.

**Explicitly out of scope:** `JobTracker-iOS/DesignSystem/JTBottomTabBar.swift` and `JTTabBarAppearance.swift` / the navigation bar behavior in `MainTabView.swift`. The user was explicit: don't touch the navbar currently in the app, neither its structure nor its colors. (Note: `JTBottomTabBar.swift` itself is currently dead code — `MainTabView` uses a plain `TabView` with `.tabItem`, styled via `JTTabBarAppearance.configure()`; `JTBottomTabBar` has no live call site. The instruction is honored either way: nothing in either file changes.)

## Goals

- Replace the brand colors in `JTTheme.swift` with the new 5-color palette, propagated through every existing call site.
- Flatten `JTAppBackground` to solid white (dropping the gradient + blurred color blobs), per explicit request.
- Keep `vert succès` (#16A34A) and `rouge urgent` (#DC2626) as the only colors outside the 5-color palette, reserved strictly for success/danger status meaning (decided earlier in this session).
- Fix the 3 latent color inconsistencies found while auditing call sites (same status/concept rendered in different colors in different screens) so the same status always reads as the same color everywhere.
- Decouple the navbar's active-tab tint from the shared `accentCyan` token so it keeps rendering exactly as it does today, unaffected by the palette change.
- Keep company logos on application cards exactly as they are (`CompanyLogoView`) — confirmed working as-is, no code changes needed there beyond inheriting the new token values it already reads.

## Non-goals

- No change to `JTBottomTabBar.swift`, `JTTabBarAppearance.swift`, or `MainTabView.swift`.
- No change to `JTSpacing`, `JTTypography`, `JTRadius`, or `JTShadowStyle` values — font sizes, spacing, and corner radii are untouched.
- No change to any screen's layout, navigation flow, or business logic.
- No new components.

## Color tokens (`JTTheme.swift`)

### Raw palette (new)

```swift
static let navy   = Color(hex: 0x023047)
static let teal   = Color(hex: 0x219EBC)
static let sky    = Color(hex: 0x8ECAE6)
static let amber  = Color(hex: 0xFFB703)
static let orange = Color(hex: 0xFB8500)
```

Exposed as `internal` (not `private`) — besides backing the legacy semantic tokens below, `sky` is also used directly by `JTFilterChip`'s selected state (see below).

### Existing tokens → new values

| Token | Old value | New value | Notes |
|---|---|---|---|
| `primaryNavy` | 0x19233F | `navy` (0x023047) | |
| `deepNavy` | 0x101A2F | 0x011C2A | darker navy, kept distinct from `primaryNavy` for `CompanyLogoView`'s avatar palette |
| `textPrimary` | 0x19233F | `navy` (0x023047) | ties body text to the brand navy |
| `accentCyan` / `pastelBlue` | 0x5B8FD4 | `teal` (0x219EBC) | |
| `accentCyanDark` | 0x4B75AE | 0x1A7E96 | darkened teal, used as text-on-light (links, "Voir tout") |
| `accent` | 0xE9695C | `orange` (0xFB8500) | |
| `primaryGradient` | light blue gradient (0x7BB0E4→0xA8C8E8) | `navy` → `teal` | now a **dark** gradient — see "Required contrast fix" below |
| `responseGradient` | `pastelBlue` → `accent` | `teal` → `orange` | cool-to-warm progress-bar gradient, same role |
| `appBackground` | light gradient (0xF4F8FD→0xFBF5F2) | flat `Color.white` | no gradient |
| `textSecondary` | 0x4F5A72 | unchanged | already AA-fixed for 4.5:1 on white, no reason to touch |
| `borderSoft` | 0xE6EEF8 | 0xE2E8F0 | aligns with the neutral gray already used consistently in mockups |
| `cardBackground`, `glassFill`, `glassBorder` | white-based | unchanged | |
| `success` | 0x39B97F | 0x16A34A | per earlier decision (kept outside the 5-color palette) |
| `warning` | 0xF4A261 | `amber` (0xFFB703) | ties "warning" directly to the palette |
| `danger` | 0xEF6461 | 0xDC2626 | per earlier decision |
| `dangerText` | 0xB23B36 | unchanged | already a correctly-darkened red for AA on tinted backgrounds |
| `gradientBlueStart`, `gradientBlueEnd`, `accent`-as-blob-color | — | **removed** | only consumers were `JTAppBackground`'s blobs, which are removed (see below) |
| `softBlue`, `mint`, `softPeach`, `lavender`, `peach` | pastel hex literals | **removed**, call sites migrated (see table below) | these 5 names were each reused for 2-3 unrelated meanings across the app (see "Consistency fixes") |

### Required contrast fix

`primaryGradient` flips from a **light** pastel gradient to a **dark** navy→teal gradient. Every place that currently paints `textPrimary` (dark) on top of `primaryGradient` must switch its foreground to `Color.white`, or the result is unreadable dark-on-dark:

- `JTPrimaryButton` — button label.
- `ProfileView`'s avatar circle — initials text.
- `ApplicationDetailView`'s edit (pencil) button — icon color.

(`JTStatCard` is unaffected — it already fills with flat `JTColors.primaryNavy`, not the gradient, and already uses white text.)

### Status colors — `statusTint(_:)` / `statusText(_:)`

```swift
static func statusTint(_ status: ApplicationStatus) -> Color {
    switch status {
    case .toApply:   sky.opacity(0.35)
    case .applied:   teal.opacity(0.16)
    case .interview: amber.opacity(0.18)
    case .offer:     success.opacity(0.16)
    case .rejected:  danger.opacity(0.13)   // unchanged
    }
}

static func statusText(_ status: ApplicationStatus) -> Color {
    switch status {
    case .rejected:  dangerText                    // unchanged, 0xB23B36
    case .offer:     Color(hex: 0x167A52)          // unchanged
    case .interview: Color(hex: 0x9A6400)          // new — darkened amber for AA on the amber tint
    default:         textPrimary
    }
}
```

### Priority colors — new `priorityTint(_:)` function

Priority currently has no shared function — each screen inlines a switch over `softBlue`/`lavender`/`softPeach`. Replace with one function, mirroring `statusTint`:

```swift
static func priorityTint(_ priority: ApplicationPriority) -> Color {
    switch priority {
    case .low:    sky.opacity(0.30)
    case .medium: amber.opacity(0.20)
    case .high:   orange.opacity(0.20)
    }
}
```

This matches the earlier decision that amber/orange carry priority/urgency, with low priority in the calm sky tone.

## Consistency fixes (found during call-site audit)

Auditing every call site of `softBlue`/`mint`/`softPeach`/`lavender`/`peach` surfaced 3 real inconsistencies — the same status or concept rendered in a different color depending on which screen you're looking at:

1. **"En cours" (applied) and "Offres" (offer) KPI tiles didn't match their own status badge color**, and didn't match each other between Dashboard/Profile and the donut chart (e.g. the donut's "Offres" segment used `mint`, but the Dashboard/Profile "Offres" stat tile used `lavender`).
2. **The donut chart's "Refusées" segment used `lavender`** instead of the red `danger` color `JTStatusBadge` uses for the exact same status.
3. **`ApplicationDetailView`'s "upcoming follow-up" date indicator used a separate `peach` token** instead of `JTColors.warning`, which `JTApplicationCard` already uses for the identical concept (a follow-up date needing attention).

Fix: anywhere a color represents a specific `ApplicationStatus`, pull it from `statusTint(_:)` (light, for tile/ring fills) or the **saturated** base color (`teal`/`amber`/`success`/`danger` directly, for the donut ring strokes which need to read clearly at a glance — pastel tints would wash out). Concretely:

| Call site | Old | New |
|---|---|---|
| `JTDonutChart` segment "En cours" (applied) | `softBlue` | `teal` |
| `JTDonutChart` segment "Entretiens" (interview) | `softPeach` | `amber` |
| `JTDonutChart` segment "Offres" (offer) | `mint` | `success` |
| `JTDonutChart` segment "Refusées" (rejected) | `lavender` | `danger` |
| Dashboard/Profile `JTStatTile` "Total" | `softBlue` | `sky.opacity(0.35)` (neutral, no status) |
| Dashboard/Profile `JTStatTile` "En cours" | `mint` | `JTColors.statusTint(.applied)` |
| Dashboard/Profile `JTStatTile` "Entretiens" | `softPeach` | `JTColors.statusTint(.interview)` |
| Dashboard/Profile `JTStatTile` "Offres" | `lavender` | `JTColors.statusTint(.offer)` |
| `ApplicationDetailView` priority `.low`/`.medium`/`.high` | `softBlue`/`lavender`/`softPeach` | `JTColors.priorityTint(priority)` |
| `ApplicationDetailView` "upcoming" date color | `peach` | `JTColors.warning` |
| `LibraryView.summaryStat` "Expériences" tint | `softBlue` | `sky.opacity(0.35)` |
| `LibraryView.summaryStat` "Formations" tint | `mint` | `success.opacity(0.16)` (unchanged role — `valueColor` is already `success`) |
| `LibraryView.summaryStat` "Compétences" tint | `softPeach` | `amber.opacity(0.18)` (unchanged role — `valueColor` is already `warning`) |
| `JTEmptyState` icon circle | `softBlue` | `sky.opacity(0.35)` |

After this migration, `softBlue`/`mint`/`softPeach`/`lavender`/`peach` have no remaining call sites and are deleted from `JTTheme.swift` (not kept as deprecated aliases — nothing references them, so there's nothing to preserve compatibility for).

## `JTFilterChip` selected state

Approved in the visual mockup: selected chip uses `sky` fill with `navy` text (not a solid `teal` fill with white text as today), unselected stays a bordered near-white pill.

```swift
.background(isSelected ? JTColors.sky : JTColors.cardBackground, in: Capsule())
.foregroundStyle(isSelected ? JTColors.primaryNavy : JTColors.textSecondary)
```

## `JTAppBackground` — flatten to white

```swift
struct JTAppBackground: View {
    var body: some View {
        Color.white.ignoresSafeArea()
    }
}
```

Drops the 3 blurred color blobs and the cool→warm gradient entirely. Call sites (`LoginView`, `SignUpView`, `LibraryView`, `DashboardView`, `ProfileView`, `ApplicationDetailView`, `NewApplicationView`, `ApplicationsListView`) are unchanged — they all just call `JTAppBackground()`.

## Navbar exclusion — decoupling `JTTabBarAppearance`

`JTTabBarAppearance.configure()` currently reads `JTColors.accentCyan` for the active tab's icon/text color. Since `accentCyan` is changing from `pastelBlue` (0x5B8FD4) to `teal` (0x219EBC) everywhere else, this file must stop reading the shared token — otherwise the navbar's active-tab color silently changes too, violating "don't touch the navbar."

Fix: inline the exact current color as a private literal in `JTTabBarAppearance.swift`, decoupling it from `JTTheme`:

```swift
private static let activeTint = UIColor(red: 0x5B / 255, green: 0x8F / 255, blue: 0xD4 / 255, alpha: 1)
```

...and use `activeTint` in place of `UIColor(JTColors.accentCyan)`. `textSecondary` (used for the inactive tab tint) is untouched by this redesign, so no decoupling needed there. No other change to this file, `MainTabView.swift`, or `JTBottomTabBar.swift`.

## Company logos

`JTApplicationCard` already renders `CompanyLogoView` (favicon-or-initials avatar) on every card — confirmed staying exactly as-is. `CompanyLogoView`'s deterministic avatar-color palette (`[accentCyan, deepNavy, primaryNavy, success, warning]`) needs no code change; it automatically picks up the new hex values once `JTTheme.swift` is updated.

## Testing / Verification

- Project has no automated UI/snapshot tests for these views (consistent with the prior redesign pass) — verification is a manual simulator pass.
- Build succeeds with no warnings introduced by the token rename/deletion (every deleted token — `softBlue`, `mint`, `softPeach`, `lavender`, `peach`, `gradientBlueStart`, `gradientBlueEnd` — must have zero remaining references, or the build fails, which is the actual check).
- Manual pass per screen: Dashboard (KPI tiles, donut chart, next-action card, weekly goal progress bar), Applications List (filter chips, status badges, favorite star), Application Detail (priority tint, edit button contrast, upcoming-date color), New Application (step indicator), Library (summary stats), Profile (avatar contrast, donut chart), Login/SignUp (background, error text).
- Specifically confirm: the navbar's active-tab color is pixel-identical to before the change (side-by-side screenshot against `main`); `JTPrimaryButton` text is legible (white-on-dark, not dark-on-dark); the app background is flat white with no visible gradient or blobs.
