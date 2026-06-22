# JTBottomTabBar Liquid Glass Rebuild Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild `JTBottomTabBar` from scratch as one internally consistent file: 5 slots (Accueil, Candidatures, +, Bibliothèque, Profil), real iOS 26 Liquid Glass material with an iOS 17 fallback, and a glass selection pill that follows a finger continuously while dragging and springs to the nearest slot on release.

**Architecture:** A single SwiftUI view, built up in layers (plain layout → glass material → animated pill on tap → drag-follow gesture), so each layer is independently buildable and screenshot-verifiable before the next is added. The structural rule that caused the prior session's blur regression — `.glassEffect()` must be the last modifier on a view that already holds real content, never a bare empty sibling — is applied from Task 2 onward.

**Tech Stack:** SwiftUI, iOS 26 `glassEffect`/`GlassEffectContainer`/`Glass` APIs gated behind `#available(iOS 26.0, *)`, `matchedGeometryEffect`, `DragGesture` + `@GestureState`.

## Global Constraints

- Deployment target stays **iOS 17.0** (from `IPHONEOS_DEPLOYMENT_TARGET` in `JobTracker.xcodeproj/project.pbxproj`) — every iOS 26-only API call must be inside an `if #available(iOS 26.0, *)` branch with a working fallback.
- `JTBottomTabBar`'s public surface (`init(selection: Binding<Int>)`, called from `MainTabView.swift` as `JTBottomTabBar(selection: $selectedTab)`) must not change — `MainTabView.swift` is not touched by this plan.
- Slot order is fixed: Accueil (tag 0), Candidatures (tag 1), + (tag 2), Bibliothèque (tag 3), Profil (tag 4) — these tags drive `MainTabView`'s `TabView` selection and must stay exactly as today.
- This project has **no UI test target** — verification for every task is "build succeeds" + a simulator screenshot, not XCTest. Don't add a UI test target as part of this plan.
- Use existing design tokens only: `JTColors` (`primaryNavy`, `accentCyan`, `accentCyanDark`, `textSecondary`, `borderSoft`, `appBackground`) and `JTSpacing` (`xs`=4, `s`=8, `m`=16, `l`=24, `xl`=32) — both in `JobTracker-iOS/DesignSystem/`. Don't invent new tokens.
- `.glassEffect(...)` must always be the last modifier applied directly to a view that already contains real content (e.g. `someHStack.glassEffect(.regular, in: Capsule())`). Never apply it to a bare `Color.clear`/`Rectangle` positioned as an independent sibling overlapping other content in the same `ZStack`/`GlassEffectContainer` — this caused the whole region (glass shape and unrelated sibling content alike) to render blurred in the prior session.

---

## Task 1: Static layout skeleton, discrete taps, no glass

**Files:**
- Modify: `JobTracker-iOS/DesignSystem/JTBottomTabBar.swift` (full replacement)

**Interfaces:**
- Produces: `struct JTBottomTabBar: View { init(selection: Binding<Int>) }` — same as today, consumed by `JobTracker-iOS/Features/Main/MainTabView.swift:26` as `JTBottomTabBar(selection: $selectedTab)`. Do not touch `MainTabView.swift`.

This task throws away whatever is currently in the working tree and rebuilds the plain (non-glass) skeleton: 5 slots, flat white capsule background, tap-to-select. This re-establishes the known-good baseline before any glass material is layered on.

- [ ] **Step 1: Replace the file with the plain skeleton**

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
            tabLabel(items[0], slot: 0)
            tabLabel(items[1], slot: 1)
            addCircle
            tabLabel(items[2], slot: 3)
            tabLabel(items[3], slot: 4)
        }
        .padding(.horizontal, JTSpacing.s)
        .frame(height: 64)
        .background(Color.white, in: Capsule())
        .shadow(color: JTColors.primaryNavy.opacity(0.12), radius: 20, x: 0, y: 8)
        .padding(.horizontal, JTSpacing.l)
    }

    private func tabLabel(_ item: (tag: Int, title: String, icon: String), slot: Int) -> some View {
        VStack(spacing: 2) {
            Image(systemName: item.icon)
                .font(.system(size: 18))
            Text(item.title)
                .font(.system(size: 10, weight: .medium))
        }
        .foregroundStyle(selection == item.tag ? JTColors.accentCyanDark : JTColors.textSecondary)
        .frame(maxWidth: .infinity)
        .padding(.vertical, JTSpacing.s)
        .contentShape(Rectangle())
        .onTapGesture { selection = item.tag }
    }

    private var addCircle: some View {
        Image(systemName: "plus")
            .font(.system(size: 20, weight: .semibold))
            .foregroundStyle(Color.white)
            .frame(width: 52, height: 52)
            .background(JTColors.primaryNavy, in: Circle())
            .shadow(color: JTColors.primaryNavy.opacity(0.35), radius: 10, x: 0, y: 4)
            .offset(y: -10)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .onTapGesture { selection = 2 }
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

- [ ] **Step 2: Build for the simulator**

Run:
```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -destination 'generic/platform=iOS Simulator' -configuration Debug build 2>&1 | grep -E "error:|BUILD SUCCEEDED|BUILD FAILED"
```
Expected: `** BUILD SUCCEEDED **`, no `error:` lines.

- [ ] **Step 3: Install, launch, and screenshot**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
DEVICE_ID=$(xcrun simctl list devices booted | grep -m1 -oE '[0-9A-F]{8}-([0-9A-F]{4}-){3}[0-9A-F]{12}')
APP_PATH="/Users/maeldupin/Library/Developer/Xcode/DerivedData/JobTracker-dslqimlxglvvehgygrlsmmnovszh/Build/Products/Debug-iphonesimulator/JobTracker.app"
BUNDLE_ID=$(plutil -extract CFBundleIdentifier raw "$APP_PATH/Info.plist")
xcrun simctl terminate "$DEVICE_ID" "$BUNDLE_ID" 2>/dev/null
xcrun simctl install "$DEVICE_ID" "$APP_PATH"
xcrun simctl launch "$DEVICE_ID" "$BUNDLE_ID"
sleep 3
xcrun simctl io "$DEVICE_ID" screenshot /tmp/jtbottomtabbar_task1.png
```
Expected: PNG written with no error. Visually confirm (read the PNG): a white capsule bar with 5 items, "Accueil" tinted cyan (default `selection = 0` from `MainTabView`'s `@State private var selectedTab = 0`), the others gray, the "+" circle navy and raised above the bar.

- [ ] **Step 4: Commit**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
git add JobTracker-iOS/DesignSystem/JTBottomTabBar.swift
git commit -m "Rebuild JTBottomTabBar as a plain tap-based skeleton

Starting point for the Liquid Glass rebuild — no glass material yet,
just the 5-slot layout and discrete tap-to-select, confirmed working
before layering anything on top."
```

---

## Task 2: Real Liquid Glass bar background with iOS 17 fallback

**Files:**
- Modify: `JobTracker-iOS/DesignSystem/JTBottomTabBar.swift`

**Interfaces:**
- Consumes: the `body` HStack from Task 1 (unchanged children).
- Produces: same `JTBottomTabBar` public surface; no change visible to `MainTabView`.

Replace the flat white capsule background with real Liquid Glass on iOS 26+, applied directly to the `HStack` (per the structural rule), keeping the iOS 17 `.ultraThinMaterial` look as a fallback.

- [ ] **Step 1: Replace the `body`'s background**

In `JobTracker-iOS/DesignSystem/JTBottomTabBar.swift`, replace:

```swift
    var body: some View {
        HStack(spacing: 0) {
            tabLabel(items[0], slot: 0)
            tabLabel(items[1], slot: 1)
            addCircle
            tabLabel(items[2], slot: 3)
            tabLabel(items[3], slot: 4)
        }
        .padding(.horizontal, JTSpacing.s)
        .frame(height: 64)
        .background(Color.white, in: Capsule())
        .shadow(color: JTColors.primaryNavy.opacity(0.12), radius: 20, x: 0, y: 8)
        .padding(.horizontal, JTSpacing.l)
    }
```

with:

```swift
    var body: some View {
        bar
            .shadow(color: JTColors.primaryNavy.opacity(0.12), radius: 20, x: 0, y: 8)
            .padding(.horizontal, JTSpacing.l)
    }

    @ViewBuilder
    private var bar: some View {
        let row = HStack(spacing: 0) {
            tabLabel(items[0], slot: 0)
            tabLabel(items[1], slot: 1)
            addCircle
            tabLabel(items[2], slot: 3)
            tabLabel(items[3], slot: 4)
        }
        .padding(.horizontal, JTSpacing.s)
        .frame(height: 64)

        if #available(iOS 26.0, *) {
            row.glassEffect(.regular, in: Capsule())
        } else {
            row
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().strokeBorder(JTColors.borderSoft.opacity(0.6), lineWidth: 1))
        }
    }
```

Note `.glassEffect(.regular, in: Capsule())` is the last modifier on `row`, the actual `HStack` holding the tab labels and add circle — not a separate `Color.clear` sibling. This is the structural rule from Global Constraints.

- [ ] **Step 2: Build**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -destination 'generic/platform=iOS Simulator' -configuration Debug build 2>&1 | grep -E "error:|BUILD SUCCEEDED|BUILD FAILED"
```
Expected: `** BUILD SUCCEEDED **`.

- [ ] **Step 3: Install, launch, screenshot**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
DEVICE_ID=$(xcrun simctl list devices booted | grep -m1 -oE '[0-9A-F]{8}-([0-9A-F]{4}-){3}[0-9A-F]{12}')
APP_PATH="/Users/maeldupin/Library/Developer/Xcode/DerivedData/JobTracker-dslqimlxglvvehgygrlsmmnovszh/Build/Products/Debug-iphonesimulator/JobTracker.app"
BUNDLE_ID=$(plutil -extract CFBundleIdentifier raw "$APP_PATH/Info.plist")
xcrun simctl terminate "$DEVICE_ID" "$BUNDLE_ID" 2>/dev/null
xcrun simctl install "$DEVICE_ID" "$APP_PATH"
xcrun simctl launch "$DEVICE_ID" "$BUNDLE_ID"
sleep 3
xcrun simctl io "$DEVICE_ID" screenshot /tmp/jtbottomtabbar_task2.png
```
Expected: the bar now has a frosted/translucent glass look (specular highlight visible on the capsule edge if the simulator is running iOS 26+) instead of flat white. **Critically: the icons and "Accueil" text must still be perfectly sharp and legible** — if they look blurred, the structural rule was violated; re-check that `.glassEffect` is on `row` directly and not on a separate sibling.

- [ ] **Step 4: Commit**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
git add JobTracker-iOS/DesignSystem/JTBottomTabBar.swift
git commit -m "Add real Liquid Glass material to the tab bar background

glassEffect is applied directly to the HStack holding the tab content,
not a separate empty sibling, per the structural rule that caused last
session's blur regression. iOS 17 fallback keeps the ultraThinMaterial
capsule look."
```

---

## Task 3: Sliding glass pill on tap (no drag yet)

**Files:**
- Modify: `JobTracker-iOS/DesignSystem/JTBottomTabBar.swift`

**Interfaces:**
- Consumes: `bar` / `tabLabel(_:slot:)` from Task 2.
- Produces: same public surface. Adds a private `@Namespace selectionNamespace` and a private `indicator` view — internal only, no external consumers.

Add the glass pill behind the selected tab's label, using `matchedGeometryEffect` so it slides (rather than pops) between tabs on tap. This is committed-selection-only — the drag-follow comes in Task 5.

- [ ] **Step 1: Add the namespace and indicator, wire it into `tabLabel`**

Add this property right after `@Binding var selection: Int`:

```swift
    @Namespace private var selectionNamespace
```

Replace `tabLabel`:

```swift
    private func tabLabel(_ item: (tag: Int, title: String, icon: String), slot: Int) -> some View {
        VStack(spacing: 2) {
            Image(systemName: item.icon)
                .font(.system(size: 18))
            Text(item.title)
                .font(.system(size: 10, weight: .medium))
        }
        .foregroundStyle(selection == item.tag ? JTColors.accentCyanDark : JTColors.textSecondary)
        .frame(maxWidth: .infinity)
        .padding(.vertical, JTSpacing.s)
        .background {
            if selection == item.tag {
                indicator
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.bouncy(duration: 0.4)) {
                selection = item.tag
            }
        }
    }

    @ViewBuilder
    private var indicator: some View {
        if #available(iOS 26.0, *) {
            Color.clear
                .glassEffect(.regular.interactive(), in: Capsule())
                .matchedGeometryEffect(id: "selectedTab", in: selectionNamespace)
        } else {
            Capsule()
                .fill(JTColors.accentCyan.opacity(0.12))
                .matchedGeometryEffect(id: "selectedTab", in: selectionNamespace)
        }
    }
```

Also update `addCircle`'s tap to animate consistently:

```swift
    private var addCircle: some View {
        Image(systemName: "plus")
            .font(.system(size: 20, weight: .semibold))
            .foregroundStyle(Color.white)
            .frame(width: 52, height: 52)
            .background(JTColors.primaryNavy, in: Circle())
            .shadow(color: JTColors.primaryNavy.opacity(0.35), radius: 10, x: 0, y: 4)
            .offset(y: -10)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.bouncy(duration: 0.4)) {
                    selection = 2
                }
            }
    }
```

Note `indicator`'s content is `Color.clear` (not a filled `Capsule()`) before `.glassEffect` — a filled shape there renders as a near-opaque tinted block that obscures the icon/label on top of it; `Color.clear` lets the glass material itself provide the only fill, which stays legible.

- [ ] **Step 2: Build**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -destination 'generic/platform=iOS Simulator' -configuration Debug build 2>&1 | grep -E "error:|BUILD SUCCEEDED|BUILD FAILED"
```
Expected: `** BUILD SUCCEEDED **`.

- [ ] **Step 3: Install, launch, screenshot default state, tap "Bibliothèque", screenshot again**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
DEVICE_ID=$(xcrun simctl list devices booted | grep -m1 -oE '[0-9A-F]{8}-([0-9A-F]{4}-){3}[0-9A-F]{12}')
APP_PATH="/Users/maeldupin/Library/Developer/Xcode/DerivedData/JobTracker-dslqimlxglvvehgygrlsmmnovszh/Build/Products/Debug-iphonesimulator/JobTracker.app"
BUNDLE_ID=$(plutil -extract CFBundleIdentifier raw "$APP_PATH/Info.plist")
xcrun simctl terminate "$DEVICE_ID" "$BUNDLE_ID" 2>/dev/null
xcrun simctl install "$DEVICE_ID" "$APP_PATH"
xcrun simctl launch "$DEVICE_ID" "$BUNDLE_ID"
sleep 3
xcrun simctl io "$DEVICE_ID" screenshot /tmp/jtbottomtabbar_task3_accueil.png
```
Expected: a translucent glass pill sits behind "Accueil" (the default selection), icon/text fully legible on top of it.

Tapping a different tab requires a touch event; since this sandbox has no `cliclick`/Quartz, use AppleScript through the Simulator window (coordinates vary by window size/position — query first):
```bash
osascript -e 'tell application "Simulator" to activate'
osascript -e 'tell application "System Events" to tell process "Simulator" to get {position, size} of window 1'
```
Use the returned `{x, y}` / `{w, h}` to click roughly at the bar's vertical position (~93% down the window) and the second slot's horizontal position (~30% across). Example, given a returned frame of `{200, 34}` / `{383, 825}`:
```bash
osascript -e 'tell application "System Events" to tell process "Simulator" to click at {315, 850}'
sleep 1
xcrun simctl io "$DEVICE_ID" screenshot /tmp/jtbottomtabbar_task3_candidatures.png
```
Expected: the glass pill is now behind "Candidatures" instead of "Accueil" — confirms `matchedGeometryEffect` + `withAnimation(.bouncy)` correctly slides it between tabs on tap. If the click misses (screenshot still shows "Accueil" highlighted), retry with adjusted coordinates — this is normal AppleScript-coordinate fiddliness, not a code problem.

- [ ] **Step 4: Commit**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
git add JobTracker-iOS/DesignSystem/JTBottomTabBar.swift
git commit -m "Add sliding glass selection pill, animated on tap

matchedGeometryEffect + withAnimation(.bouncy) make the pill morph
between tab positions instead of popping instantly. Color.clear (not a
filled shape) under glassEffect keeps the label legible on top."
```

---

## Task 4: Distinct glass treatment for the "+" circle

**Files:**
- Modify: `JobTracker-iOS/DesignSystem/JTBottomTabBar.swift`

**Interfaces:**
- Consumes: `addCircle` from Task 3.
- Produces: same public surface.

Give the raised "+" button its own independent glass shape (tinted navy) on iOS 26+, instead of a flat solid circle, while keeping the iOS 17 fallback as the current solid navy circle.

- [ ] **Step 1: Replace `addCircle`**

```swift
    @ViewBuilder
    private var addCircle: some View {
        Group {
            if #available(iOS 26.0, *) {
                Color.clear
                    .glassEffect(.regular.tint(JTColors.primaryNavy).interactive(), in: Circle())
            } else {
                JTColors.primaryNavy
                    .clipShape(Circle())
                    .shadow(color: JTColors.primaryNavy.opacity(0.35), radius: 10, x: 0, y: 4)
            }
        }
        .frame(width: 52, height: 52)
        .overlay(
            Image(systemName: "plus")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.white)
        )
        .offset(y: -10)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.bouncy(duration: 0.4)) {
                selection = 2
            }
        }
    }
```

This removes the old `.background(JTColors.primaryNavy, in: Circle())` + manual `.shadow` (iOS 26 path) in favor of `.glassEffect(.regular.tint(JTColors.primaryNavy).interactive(), in: Circle())`, sized to its own 52×52 frame — not a bar-width layer — keeping it compliant with the structural rule.

- [ ] **Step 2: Build**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -destination 'generic/platform=iOS Simulator' -configuration Debug build 2>&1 | grep -E "error:|BUILD SUCCEEDED|BUILD FAILED"
```
Expected: `** BUILD SUCCEEDED **`.

- [ ] **Step 3: Install, launch, screenshot**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
DEVICE_ID=$(xcrun simctl list devices booted | grep -m1 -oE '[0-9A-F]{8}-([0-9A-F]{4}-){3}[0-9A-F]{12}')
APP_PATH="/Users/maeldupin/Library/Developer/Xcode/DerivedData/JobTracker-dslqimlxglvvehgygrlsmmnovszh/Build/Products/Debug-iphonesimulator/JobTracker.app"
BUNDLE_ID=$(plutil -extract CFBundleIdentifier raw "$APP_PATH/Info.plist")
xcrun simctl terminate "$DEVICE_ID" "$BUNDLE_ID" 2>/dev/null
xcrun simctl install "$DEVICE_ID" "$APP_PATH"
xcrun simctl launch "$DEVICE_ID" "$BUNDLE_ID"
sleep 3
xcrun simctl io "$DEVICE_ID" screenshot /tmp/jtbottomtabbar_task4.png
```
Expected: the "+" circle has a navy-tinted glassy look (specular highlight) rather than a flat solid fill, the white plus icon stays sharp and centered, and the rest of the bar/pill from Task 3 is unaffected.

- [ ] **Step 4: Commit**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
git add JobTracker-iOS/DesignSystem/JTBottomTabBar.swift
git commit -m "Give the + button its own tinted glass circle on iOS 26+"
```

---

## Task 5: Continuous drag-follow with snap-on-release

**Files:**
- Modify: `JobTracker-iOS/DesignSystem/JTBottomTabBar.swift`

**Interfaces:**
- Consumes: `bar`, `tabLabel(_:slot:)`, `addCircle`, `indicator` from Tasks 2–4.
- Produces: same public surface. Replaces per-label `.onTapGesture` with one shared `DragGesture` on the whole bar.

This is the highest-risk task — it's exactly where the prior session introduced the blur regression. Follow the structure precisely: the indicator stays nested in `tabLabel`'s `.background` (not promoted to a bare top-level sibling), and only the *position math* changes to read from a new `@GestureState`.

- [ ] **Step 1: Add drag state and helper functions**

Add after `@Namespace private var selectionNamespace`:

```swift
    @GestureState private var dragLocationX: CGFloat?
```

Add two new private helpers (anywhere in the type, e.g. just above `tabLabel`):

```swift
    private func liveSlot(slotWidth: CGFloat, totalWidth: CGFloat) -> Int? {
        guard let x = dragLocationX else { return nil }
        return slotIndex(for: x, slotWidth: slotWidth, totalWidth: totalWidth)
    }

    private func slotIndex(for x: CGFloat, slotWidth: CGFloat, totalWidth: CGFloat) -> Int {
        let clamped = min(max(x, 0), totalWidth - 1)
        return min(max(Int(clamped / slotWidth), 0), 4)
    }
```

- [ ] **Step 2: Wrap the bar in a `GeometryReader` and attach the drag gesture**

Replace `body`:

```swift
    var body: some View {
        GeometryReader { geo in
            let slotWidth = geo.size.width / 5
            let activeSlot = liveSlot(slotWidth: slotWidth, totalWidth: geo.size.width) ?? selection

            bar(slotWidth: slotWidth, totalWidth: geo.size.width, activeSlot: activeSlot)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .updating($dragLocationX) { value, state, _ in
                            state = value.location.x
                        }
                        .onEnded { value in
                            let slot = slotIndex(for: value.location.x, slotWidth: slotWidth, totalWidth: geo.size.width)
                            withAnimation(.bouncy(duration: 0.4)) {
                                selection = slot
                            }
                        }
                )
        }
        .frame(height: 64)
        .shadow(color: JTColors.primaryNavy.opacity(0.12), radius: 20, x: 0, y: 8)
        .padding(.horizontal, JTSpacing.l)
    }
```

- [ ] **Step 3: Thread `activeSlot` through `bar`, `tabLabel`, and `addCircle`; make the indicator position continuous**

Replace `bar`, `tabLabel`, `indicator`, and `addCircle` with:

```swift
    @ViewBuilder
    private func bar(slotWidth: CGFloat, totalWidth: CGFloat, activeSlot: Int) -> some View {
        let row = HStack(spacing: 0) {
            tabLabel(items[0], slot: 0, activeSlot: activeSlot)
            tabLabel(items[1], slot: 1, activeSlot: activeSlot)
            addCircle(isActive: activeSlot == 2)
            tabLabel(items[2], slot: 3, activeSlot: activeSlot)
            tabLabel(items[3], slot: 4, activeSlot: activeSlot)
        }
        .padding(.horizontal, JTSpacing.s)
        .frame(height: 64)
        .background(alignment: .leading) {
            if activeSlot != 2 {
                let indicatorWidth = slotWidth - JTSpacing.s * 2
                indicator
                    .frame(width: indicatorWidth, height: 48)
                    .offset(x: indicatorOffsetX(
                        slotWidth: slotWidth,
                        totalWidth: totalWidth,
                        indicatorWidth: indicatorWidth,
                        activeSlot: activeSlot
                    ))
            }
        }

        if #available(iOS 26.0, *) {
            row.glassEffect(.regular, in: Capsule())
        } else {
            row
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().strokeBorder(JTColors.borderSoft.opacity(0.6), lineWidth: 1))
        }
    }

    /// While dragging, the indicator tracks the raw touch X continuously (no slot-snapping)
    /// so it visually follows the finger; it only settles to a slot's center once the drag ends.
    private func indicatorOffsetX(slotWidth: CGFloat, totalWidth: CGFloat, indicatorWidth: CGFloat, activeSlot: Int) -> CGFloat {
        guard let x = dragLocationX else {
            return CGFloat(activeSlot) * slotWidth + JTSpacing.s
        }
        let center = min(max(x, indicatorWidth / 2), totalWidth - indicatorWidth / 2)
        return center - indicatorWidth / 2
    }

    @ViewBuilder
    private var indicator: some View {
        if #available(iOS 26.0, *) {
            Color.clear
                .glassEffect(.regular.interactive(), in: Capsule())
                .matchedGeometryEffect(id: "selectedTab", in: selectionNamespace)
        } else {
            Capsule()
                .fill(JTColors.accentCyan.opacity(0.12))
                .matchedGeometryEffect(id: "selectedTab", in: selectionNamespace)
        }
    }

    private func tabLabel(_ item: (tag: Int, title: String, icon: String), slot: Int, activeSlot: Int) -> some View {
        VStack(spacing: 2) {
            Image(systemName: item.icon)
                .font(.system(size: 18))
            Text(item.title)
                .font(.system(size: 10, weight: .medium))
        }
        .foregroundStyle(activeSlot == slot ? JTColors.accentCyanDark : JTColors.textSecondary)
        .frame(maxWidth: .infinity)
        .padding(.vertical, JTSpacing.s)
    }

    @ViewBuilder
    private func addCircle(isActive: Bool) -> some View {
        Group {
            if #available(iOS 26.0, *) {
                Color.clear
                    .glassEffect(.regular.tint(JTColors.primaryNavy).interactive(), in: Circle())
            } else {
                JTColors.primaryNavy
                    .clipShape(Circle())
                    .shadow(color: JTColors.primaryNavy.opacity(0.35), radius: 10, x: 0, y: 4)
            }
        }
        .frame(width: 52, height: 52)
        .overlay(
            Image(systemName: "plus")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.white)
        )
        .scaleEffect(isActive ? 1.08 : 1.0)
        .offset(y: -10)
        .frame(maxWidth: .infinity)
    }
```

Note what changed structurally and why each part is still safe:
- `tabLabel` and `addCircle` lost their individual `.onTapGesture` handlers — the single `DragGesture` on the whole bar (Step 2) now handles all selection, both taps (zero-distance drags) and real drags, through one code path.
- The indicator is still composed via `.background(alignment: .leading) { ... }` *on the same `row`* that receives `.glassEffect` — never promoted to a top-level sibling. This is the exact thing that broke last time; don't restructure it as a `ZStack` sibling of `row`.
- `addCircle`'s glass call is anchored to its own 52×52 `Color.clear`, never the full bar width.

- [ ] **Step 4: Build**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -destination 'generic/platform=iOS Simulator' -configuration Debug build 2>&1 | grep -E "error:|BUILD SUCCEEDED|BUILD FAILED"
```
Expected: `** BUILD SUCCEEDED **`. If you see `error: cannot find 'dragLocationX'` or similar, check Step 1 was added inside the `JTBottomTabBar` struct body, not outside it.

- [ ] **Step 5: Install, launch, screenshot — confirm no blur regression**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
DEVICE_ID=$(xcrun simctl list devices booted | grep -m1 -oE '[0-9A-F]{8}-([0-9A-F]{4}-){3}[0-9A-F]{12}')
APP_PATH="/Users/maeldupin/Library/Developer/Xcode/DerivedData/JobTracker-dslqimlxglvvehgygrlsmmnovszh/Build/Products/Debug-iphonesimulator/JobTracker.app"
BUNDLE_ID=$(plutil -extract CFBundleIdentifier raw "$APP_PATH/Info.plist")
xcrun simctl terminate "$DEVICE_ID" "$BUNDLE_ID" 2>/dev/null
xcrun simctl install "$DEVICE_ID" "$APP_PATH"
xcrun simctl launch "$DEVICE_ID" "$BUNDLE_ID"
sleep 3
xcrun simctl io "$DEVICE_ID" screenshot /tmp/jtbottomtabbar_task5.png
```
Expected: identical sharp appearance to Task 4's screenshot — bar, pill, icons, "+" circle all crisp, no blur anywhere. This is the critical regression check: if anything looks blurred, the bug from the prior session has resurfaced; re-read the structural rule in Global Constraints and check `bar`'s `.background { }` closure wasn't turned into a `ZStack` sibling.

- [ ] **Step 6: Confirm a tap still lands the correct selection**

Using the same AppleScript approach as Task 3 Step 3 (query the Simulator window frame, click near the bar's vertical position at a different slot's horizontal position), tap a slot other than the current selection and re-screenshot. Expected: the pill and tinted icon move to the tapped slot. (True continuous mid-drag motion cannot be scripted in this sandbox — no `cliclick`/Quartz available — so this step only confirms the tap-as-zero-distance-drag path through `onEnded`. Flag to the user that hands-on testing on a simulator/device is needed to confirm the live-follow-while-dragging behavior.)

- [ ] **Step 7: Commit**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
git add JobTracker-iOS/DesignSystem/JTBottomTabBar.swift
git commit -m "Make the selection pill follow the finger continuously while dragging

A single DragGesture(minimumDistance: 0) on the whole bar replaces the
per-label tap gestures. @GestureState tracks the live touch X with no
implicit animation, so the pill is glued to the finger during a drag;
withAnimation(.bouncy) only kicks in on release, springing the pill to
the nearest slot's center and committing the selection.

The indicator stays nested inside the bar's own background closure
rather than becoming a ZStack sibling, keeping the structural rule that
avoids the blur regression from the previous attempt."
```

---

## Task 6: Full regression pass

**Files:** none (verification only)

**Interfaces:** none — this task only re-validates the whole app still works.

- [ ] **Step 1: Full app build**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -destination 'generic/platform=iOS Simulator' -configuration Debug build 2>&1 | grep -E "error:|BUILD SUCCEEDED|BUILD FAILED"
```
Expected: `** BUILD SUCCEEDED **`.

- [ ] **Step 2: Run the existing unit test suite**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' test -only-testing:JobTrackerTests 2>&1 | tail -20
```
Expected: `** TEST SUCCEEDED **`. (This suite covers `JTColorsTests`, `JobApplicationTests`, `LibraryItemTests` — none reference `JTBottomTabBar`, so this is purely a no-regression check on the rest of the app, not new coverage for this component.)

- [ ] **Step 3: Screenshot all 5 committed selection states**

Reuse the install/launch commands from Task 5 Step 5, then for each of the 5 tabs: tap it (via the AppleScript approach from Task 3 Step 3, adjusting click coordinates per slot), screenshot, and visually confirm: pill under the correct slot, that slot's icon/label tinted `JTColors.accentCyanDark`, everything else tinted `JTColors.textSecondary`, no blur, "+" circle glassy and navy-tinted throughout.

- [ ] **Step 4: Clean up build artifacts**

```bash
cd "/Users/maeldupin/Desktop/JobTracker - ADMIN/JobtrackerApp"
git status --short
```
Expected: only `build.log` and `build/` listed as untracked (pre-existing, intentionally untracked — do not add them). No other modified/untracked files should remain — everything from Tasks 1–5 should already be committed.
