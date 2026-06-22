# JTBottomTabBar — Liquid Glass Rebuild

## Context

`JTBottomTabBar` (the floating bottom navigation bar with 5 slots: Accueil, Candidatures, +, Bibliothèque, Profil) went through several incremental patches this session trying to adopt real iOS 26 Liquid Glass (`glassEffect`, `GlassEffectContainer`, `.glassProminent`):

1. First pass: real `glassEffect` on the bar + `.glassProminent` button style for "+". Worked, but the selected-tab highlight was still a flat, instantly-toggled color fill — no glass material, no animation, so it read as "frozen, no liquid droplet."
2. Second pass: added a `matchedGeometryEffect`-driven glass pill that morphs between tabs on tap. Fixed the "frozen" complaint, but only animates on tap/release, not while a finger is down and moving.
3. Third pass: added a `DragGesture` so the pill would continuously track the raw touch X while dragging. This introduced a real regression — applying `.glassEffect()` to an empty `Color.clear` sibling that spatially overlapped real content (icons/labels) inside the same `GlassEffectContainer` caused the **entire bar, including the icons and text, to render blurred**.
4. Fourth pass (current uncommitted state): fixed the blur by restructuring so `.glassEffect()` is always the last modifier applied directly to the view that contains the real content, never a bare decorative sibling. Confirmed sharp via screenshots, but the live drag-following itself was never verified against a real continuous touch move (this sandbox has no `cliclick`/Quartz to script a true mouse-down → move → up sequence) — only discrete taps were confirmed to land correctly.

The user asked to throw away the incremental patches and rebuild the component once, cleanly, with the lesson from failure #3 baked in as a structural rule from the start, keeping the continuous drag-follow behavior (rejected the simpler tap-only alternative).

Only one commit landed from this work so far: `734360d` (first pass). Everything since is uncommitted working-tree state on `JobTracker-iOS/DesignSystem/JTBottomTabBar.swift` and will be fully replaced.

## Goals

- Rebuild `JTBottomTabBar` from scratch as a single, internally consistent implementation (not another patch on top of the existing file).
- Real iOS 26 Liquid Glass material via `glassEffect`/`GlassEffectContainer`/`Glass`, with a `#available(iOS 26.0, *)` fallback to the previous `.ultraThinMaterial` capsule look — deployment target stays iOS 17.0, unchanged.
- Five slots in order: Accueil, Candidatures, **+** (raised CTA), Bibliothèque, Profil.
- A single glass "pill" indicator shows the active slot. While a finger is down on the bar, the pill tracks the raw touch X continuously (no snapping mid-drag). On release, it springs to the center of the nearest slot and that slot becomes the committed selection.
- Tab icon/label tint follows the *live* slot under the touch while dragging, not just the committed selection, so color feedback feels connected to the drag.
- The "+" slot stays visually distinct (raised navy glass circle, no label) and is selectable like any other slot (tap or drag-release lands on it); behavior on selection (switching to the "Nouvelle candidature" tab) is unchanged from today.
- No regressions to the rest of the app: this is a self-contained file swap, `MainTabView` keeps the same `JTBottomTabBar(selection:)` call site.

## Non-goals

- No change to what selecting each slot *does* (still drives `MainTabView`'s `TabView` selection 0–4, same tags as today).
- No change to the top navigation bars or any other screen — scope is this one file.
- No new automated test coverage — this is a SwiftUI visual/gesture component with no existing tests in the suite, and UI gesture testing is out of scope for this pass.
- No attempt to script a real finger-drag in this sandbox for verification; static rendering and tap behavior will be verified here, continuous drag-tracking is verified by the user on a simulator/device.

## Structural rule (carried over from the failed third pass)

`.glassEffect(...)` must always be the **last modifier on a view that already contains real content** — e.g. `someHStack.glassEffect(.regular, in: Capsule())`. It must never be applied to a bare, empty `Color.clear`/`Rectangle` that sits as an independent sibling layered behind or alongside other real content inside the same `ZStack` or `GlassEffectContainer`. Violating this caused the whole region (including unrelated sibling content) to render blurred, because the glass/lensing render pass appears to absorb everything spatially overlapping it within the container rather than just its own declared shape.

Concretely, this means:
- The bar's own background glass is the final modifier on the `HStack` that holds the 5 slots — not a separate `Color.clear` capsule placed behind it.
- The sliding pill indicator is composed via `.background(alignment: .leading) { pill }` *on that same HStack*, so it's nested content of the glass-bearing view, not a parallel top-level sibling.
- The "+" circle gets its own independent `glassEffect` call, but it is anchored to its own correctly-sized content (a 52×52 circle), never a full-bar-width empty layer.

## Architecture

**State:**
- `@Binding var selection: Int` — unchanged contract with `MainTabView` (tags 0–4).
- `@GestureState private var dragLocationX: CGFloat?` — live touch X while a finger is down; automatically resets to `nil` when the gesture ends, with no implicit animation (so live tracking has zero lag).
- `@Namespace private var selectionNamespace` — used by `matchedGeometryEffect` purely for the indicator's show/hide transition when the touch crosses the "+" slot (which has no indicator).

**Layout:**
- `GeometryReader` gives the bar's total width → `slotWidth = width / 5`.
- `activeSlot` (drives both the pill's position and the icon/label tint) = the slot under `dragLocationX` if a finger is down, else the committed `selection`.
- One `HStack` with 5 fixed-width children (4 plain icon+label slots, 1 raised "+" circle), composed with the pill in its `.background`, then `.glassEffect(.regular, in: Capsule())` applied directly to that `HStack` as the final step (per the structural rule above). Wrapped in `GlassEffectContainer` so the pill and the "+" circle's independent glass shapes can blend naturally when they're close together.
- The pill's `.offset(x:)`:
  - While dragging: `clamp(dragLocationX, half-pill-width, totalWidth - half-pill-width) - half-pill-width` — direct 1:1 tracking.
  - At rest: `CGFloat(activeSlot) * slotWidth + inset` — the settled slot center.
- A single `DragGesture(minimumDistance: 0)` on the whole bar (covers taps and drags through the same code path):
  - `.updating($dragLocationX)` writes the live X with no animation.
  - `.onEnded` computes the nearest slot from the release X and commits `selection = slot` inside `withAnimation(.bouncy(duration: 0.4))`, producing the spring-snap.

**Fallback (`< iOS 26`):**
- Same `HStack`/pill/circle structure; `.glassEffect` calls are swapped for `.background(.ultraThinMaterial, in: Capsule())` (bar), a flat `JTColors.accentCyan.opacity(0.12)` capsule (pill — `matchedGeometryEffect` and the drag-tracking offset math still apply, so it still slides), and a solid `JTColors.primaryNavy` circle (the "+" button). No `#available`-gated API is referenced outside these `if #available(iOS 26.0, *)` branches.

## Verification plan

- `xcodebuild build` for both a generic iOS Simulator destination (exercises the iOS 26+ glass path) — the `<iOS 26` fallback branch is compiled but not exercised at runtime in this environment, same as today's risk profile.
- Install + launch on the booted simulator, screenshot each of the 5 committed selection states to confirm: bar and icons render sharp (no blur regression), pill is legible and positioned under the active slot, "+" circle keeps its raised navy glass look.
- Confirm a tap on each slot lands the selection correctly (discrete taps are scriptable here via AppleScript clicks; true continuous mid-drag motion is not, given no `cliclick`/Quartz available in this sandbox) — flagged to the user as needing their own hands-on confirmation.
