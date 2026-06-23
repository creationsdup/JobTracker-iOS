# JobTracker iOS — Dashboard (Accueil) Redesign

## Context

The current Dashboard screen (`DashboardView.swift` / `DashboardViewModel.swift`) is too dense: header, a 4-tile KPI grid, a separate "Statistiques" donut card duplicating the same counts, a weekly goal card, a "Prochaine action" card, a separate "À faire aujourd'hui" list (redundant with "Prochaine action"), and a "Candidatures récentes" list — six stacked sections in total. The user wants it condensed so the most important information (KPIs + next action) is visible without scrolling, and wants the card style brought in line with the flatter look established by the recent five-color palette pass ([[2026-06-23-five-color-palette-redesign-design]]), rather than the current translucent glass look.

This is a content/structure condensation plus a card-style pass — not a new feature. No new data is introduced; everything already exists on `DashboardViewModel`, except the toggle preference and the multi-action list (currently the view model only exposes a single next action).

## Goals

- Reduce the Dashboard to 4 sections: header, "Vue d'ensemble" (KPIs), "Objectif de la semaine", "Prochaines actions".
- Remove "À faire aujourd'hui" and "Candidatures récentes" entirely — their content (next concrete action, recent activity) is already covered or superseded by the sections kept.
- Merge the KPI tiles and the status-distribution donut into one card ("Vue d'ensemble") with a Cases/Graph toggle, removing the duplication between them.
- Restyle cards from the current glass look (`JTGlassCard`: translucent white fill, white border, soft shadow) to a flat/mat look: opaque white fill, no border, near-invisible shadow.
- Turn "Prochaine action" into "Prochaines actions": a horizontally swipeable, full-width-card carousel with a count badge and dot pagination, so the screen's height stays fixed regardless of how many actions exist.

## Non-goals

- No change to `JTColors` tokens, the five-color palette, or any other screen (Applications, Library, Profile, Goals, etc.).
- No change to `MainTabView`, navigation, or the tab bar.
- No backend/API changes — `ApplicationService.fetchAll()` remains the only data source.
- No change to `JTSpacing`, `JTTypography`, or `JTRadius` scales.
- The donut chart math/segments logic is reused as-is (`JTDonutChart`); only its container and presentation context change.

## Section 1 — Header

Drop the subtitle line ("Voici le suivi de tes candidatures"). Keep the greeting title ("Bonjour Maël 👋") and the date line below it, unchanged otherwise.

## Section 2 — "Vue d'ensemble" card (KPIs)

One flat card titled "Vue d'ensemble", with a small segmented toggle ("Cases" / "Graph") at the top-right of the card header, next to the title.

**Cases mode (default on first launch):** the existing 2×2 grid of `JTStatTile`s — Total, En cours, Entretiens, Offres — same values as today (`viewModel.totalCount`, `.inProgressCount`, `.interviewCount`, `.offerCount`), restyled to flat tinted tiles (solid light tint background, no border/shadow) instead of the current `JTStatTile` glass look.

**Graph mode:** a centered, enlarged donut (reusing `JTDonutChart`'s segment data — same `statusSegments` computed today from `pipelineCounts`), with a horizontal legend row below it (colored dot + label per segment, no counts needed in the legend since the center label gives the total). The center label shows the total count on one line and "total" on a second, smaller line — sized so it never collides with the ring regardless of digit count (cap at 2 lines, fixed `minimumScaleFactor` if total exceeds 3 digits).

**Toggle persistence:** the chosen mode is saved to `UserDefaults` (key e.g. `dashboard.kpiDisplayMode`) and restored on next app launch. Default is "Cases" when no preference is stored yet.

**Status distribution card removal:** the existing standalone "Statistiques" section (`statusDistributionCard`) is deleted; its donut becomes the Graph mode of this card instead.

## Section 3 — "Objectif de la semaine" card

Unchanged in content and logic (`weeklyGoalCard` as it exists today: progress text, percentage, gradient progress bar) — only restyled to the flat card look. Moves to **before** "Prochaines actions" in the stack (today it's between the donut and "Prochaine action"; the relative position to the KPI card is unchanged, only what follows it changes).

## Section 4 — "Prochaines actions" carousel

Replaces today's single "Prochaine action" card and the separate "À faire aujourd'hui" list.

- Section title "Prochaines actions" with a small circular navy badge showing the action count, to its right.
- A horizontally swipeable carousel, one full-width card visible at a time (paging behavior, not partial-peek).
- Each card: icon tile (flat, solid-color square, not a translucent circle) + title + subtitle, same visual content as today's single next-action card (e.g. "Relancer Airbus" / "Relance prévue demain").
- Dot pagination centered below the carousel, one dot per action, current page filled navy, others light gray — only shown when there's more than one action (a single action shows no dots).
- Empty state: if there are zero actions, show one card with a neutral message (e.g. "Aucune action en attente" / "Ton pipeline est à jour"), no badge count (or badge showing 0), no dots.

**New view-model surface needed:** today `DashboardViewModel` only computes a single `nextActionTitle`/`nextActionSubtitle` pair and a separate `todayActions: [String]` list. This section needs a unified `[DashboardAction]` list (each with icon name, tint color, title, subtitle) built from the same underlying logic already present (next follow-up, interview prep reminder, weekly-goal-shortfall reminder) — consolidating what `nextActionTitle`/`nextActionSubtitle`/`todayActions` separately compute today into one ordered list, capped at 3 items like `todayActions` is today.

## Card style (applies to all cards on this screen)

Flat/mat style, replacing `JTGlassCard` for this screen's cards:
- Background: opaque `Color.white` (not `glassFill`/translucent).
- No border (drop the `glassBorder` stroke).
- Shadow: near-invisible (`JTShadowStyle.card`'s color/radius kept but it's already subtle — verify it reads as "barely there" at opacity; tighten if needed, e.g. radius down from 12 to a smaller value, y-offset down from 8).
- Icon tiles switch from translucent circular pills (e.g. `Circle().fill(JTColors.amber.opacity(0.18))`) to solid rounded-square tiles (e.g. `RoundedRectangle(cornerRadius: 14).fill(JTColors.amber)`), with the icon rendered in white on top instead of in the tint color.

This is a Dashboard-only restyle. Whether to introduce a shared flat-card component (vs. one-off styling per card) is left to the implementation plan to decide, weighing reuse against not touching other screens that still use `JTGlassCard`.

## Removed surface

- `statusDistributionCard` (the standalone donut section) — folded into the KPI card's Graph mode.
- `todaySection` / `todoRow` ("À faire aujourd'hui") — folded into "Prochaines actions".
- `recentActivitySection` ("Candidatures récentes") — removed, no replacement.
- `DashboardViewModel.todayActions`, `.nextActionTitle`, `.nextActionSubtitle`, `.recentApplications` — replaced by the new `[DashboardAction]` list (recent applications are dropped entirely, no longer shown on this screen).

## Testing

- `DashboardViewModelTests` (or equivalent, if none exist yet, this is a good time to add minimal coverage): verify the action list is built correctly for the cases already covered by today's logic (follow-up due, interview pending, weekly goal short), capped at 3, and empty when none apply.
- Manual verification in Simulator: toggle Cases/Graph and relaunch the app (or re-trigger view model init) to confirm the preference persists; swipe the actions carousel with 0, 1, and 3+ mock actions to confirm paging and dot behavior.
