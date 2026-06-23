# Goals ("Objectifs") Page Redesign — Design Spec

## Context

The web app's `/goals` page (`src/pages/GoalsPage.tsx`) lets a user define a job-search
objective (target roles, contract types, locations, companies, sectors, keywords,
experience level, target date, monthly application target) and shows a coherence
score comparing that objective against their actual applications, a breakdown by
match level, and auto-generated recommendations. It also has a "Créer avec l'IA"
flow that turns free text into a structured goal draft via an LLM.

The iOS app already has a `Goal` model, a `GoalService.fetchAll()`, and a minimal
`GoalsView`/`GoalsViewModel` (checkpoint-committed, not yet reviewed/extended) that
lists goals read-only with no scoring, no create/edit, and no AI generation. This
spec covers building the real Objectifs screen to parity with the web app's
functionality, adapted to native iOS patterns (no sidebar, no desktop tabs, no
copy-pasted web layout — per CLAUDE.md).

## Goals

1. Show a coherence score (and category breakdown, match-level distribution,
   recommendations) for the active goal vs. the user's applications — computed
   locally on-device, matching the web app's logic exactly.
2. Allow creating/editing goals via a native multi-step form.
3. Allow generating a goal draft from free text via the same Supabase
   `ai-assistant` Edge Function the web app uses (OpenAI GPT-4o), with a review
   step before saving.
4. Support multiple goals, with one "active" goal at a time.

## Non-goals

- No new backend/Edge Function work — reuse `ai-assistant` exactly as the web
  app calls it.
- No iPad-specific two-column layout — iPhone only, single-column stacked cards.
- No offline/local caching beyond what `GoalsViewModel`'s existing load/refresh
  pattern already does.

## Screen structure (`GoalsView`)

1. **Header** — `JTPageHeader(title: "Objectifs")` with two trailing actions:
   a sparkle "Créer avec l'IA" button and a "+" button for manual creation.
2. **Goal switcher** — shown only when `goals.count > 1`. Horizontal scroll of
   `JTFilterChip`s: "Vue d'ensemble" first (selects the active goal, or the
   first goal if none is active), then one chip per goal (label from
   `goalTitle(goal)`, existing helper). Selecting a chip scopes the rest of the
   screen to that goal.
3. **Hero card** — shown only for the active goal. New `JTHeroCard` component
   (`JobTracker-iOS/DesignSystem/JTHeroCard.swift`): opaque `JTColors.primaryNavy`
   background, white text, same corner radius as `JTFlatCard`. `JTGlassCard`'s
   existing translucent-white style doesn't fit a dark hero, so this is a new
   small component rather than a reuse. Content: target icon, target
   title/role, a one-line summary of contract types + locations, target date
   ("avant <mois> <année>" if set), and a "Modifier" button opening
   `GoalFormView` in edit mode for that goal.
4. **Critères de recherche card** — flat card (`JTFlatCard`), read-only tag
   groups for: rôles, contrats, lieux, entreprises, secteurs, mots-clés
   recherchés, mots-clés exclus, niveau d'expérience. Each group renders only
   if non-empty; group label + wrapped `JTFilterChip`-styled (non-interactive)
   tags.
5. **Score global de cohérence card** — flat card. Large percentage
   (`globalScore`, average of all `matches[].totalScore`, 0 if no matches) with
   a `JTMatchBadge`-style color (reuse `JTMatchBadge`'s color thresholds:
   ≥75 success, 50–74 warning, <50 danger). Below it, the 7-category breakdown
   (`categoryAverages`) as thin horizontal bars, one per category, labeled in
   French (Intitulé, Contrat, Localisation, Entreprise, Secteur, Mots-clés,
   Expérience).
6. **Répartition des candidatures card** — flat card, new
   `JTLevelDistributionChart` component: one horizontal bar per `MatchLevel`
   (in order: Très cohérent, Cohérent, Moyen, Peu cohérent, Hors cible) showing
   count and percentage of `matches`. Color mapping: Très cohérent → success,
   Cohérent → teal, Moyen → amber, Peu cohérent → sky-deemphasized
   (`JTColors.textSecondary`-tinted bar), Hors cible → danger.
7. **Recommandations card** — flat card, lightbulb icon header, bulleted list
   from `recommendations` (max 4 entries).

**Empty state** (`goals.isEmpty`): single `JTEmptyState` replacing the whole
list — title "Aucun objectif", message "Définis ton premier objectif pour
cadrer ta recherche.", two actions: "Créer avec l'IA" and "Créer manuellement".

## Data layer

### `GoalMatchingEngine` (new, `JobTracker-iOS/Services/GoalMatchingEngine.swift`)

Pure functions, no Supabase/SwiftUI dependency — direct port of
`src/lib/jobMatching.ts`. No behavior changes from the web version.

```swift
enum MatchLevel: String {
    case veryConsistent = "Très cohérent"
    case consistent = "Cohérent"
    case medium = "Moyen"
    case lowConsistency = "Peu cohérent"
    case offTarget = "Hors cible"
}

enum MatchConfidence: String {
    case high = "Haute"
    case medium = "Moyenne"
    case low = "Faible"
}

struct CategoryScores {
    var title: Int
    var contract: Int
    var location: Int
    var company: Int
    var sector: Int
    var keywords: Int
    var experience: Int
}

struct MatchResult {
    var totalScore: Int
    var level: MatchLevel
    var confidence: MatchConfidence
    var categoryScores: CategoryScores
    var reasons: [String]
    var warnings: [String]
    var missingData: [String]
}

struct JobMatchInput {
    var title: String
    var company: String
    var location: String?
    var contract: String?
    var text: String
}

enum GoalMatchingEngine {
    static func applicationToJobMatchInput(_ application: JobApplication) -> JobMatchInput
    static func calculateMatch(_ job: JobMatchInput, against goal: Goal) -> MatchResult
    static func buildRecommendations(goal: Goal?, matches: [MatchResult]) -> [String]
}
```

Internals to port verbatim (same thresholds/weights/word lists as the web
version — see `src/lib/jobMatching.ts` lines 1–273):

- `normalizeText`, `containsPhrase` (word-boundary), `eitherContains`
  (bidirectional substring), `wordOverlapRatio` (stopword-filtered)
- Per-category scorers: `scoreTitle`, `scoreContract`, `scoreLocation` (incl.
  `IDF_ALIASES`/`IDF_NAMES`/`FOREIGN_HINTS` word lists), `scoreCompany`,
  `scoreSector`, `scoreKeywords` (incl. excluded-keyword penalty),
  `scoreExperience` (incl. `SENIOR_HINTS`/`JUNIOR_HINTS`)
- Weights: title 0.25, contract 0.15, location 0.15, company 0.15, sector 0.10,
  keywords 0.15, experience 0.05
- `levelFor(score:)` thresholds: ≥75 veryConsistent, ≥60 consistent, ≥45
  medium, ≥30 lowConsistency, else offTarget
- `confidenceFor(missingCount:)`: 0 → high, ≤2 → medium, else → low
- Global excluded-keyword penalty: `min(15, excludedHits * 5)` subtracted
  from the weighted sum, final score clamped to `5...100`
- `buildRecommendations`: same 4 rules (role count ≤1 → "objectif trop
  large"; >40% of matches with location category <45 → location warning;
  ≥50% of matches with sector category ≥75 → sector praise; average
  missingData per match ≥2 → "pas assez d'infos"), capped at 4 results, same
  fallback message when goal is nil or no issues found.

### Active-application filter

Web's `ACTIVE_STATUSES` (WISHLIST/APPLIED/PHONE_SCREEN/INTERVIEW/
TECHNICAL_TEST/OFFER/ACCEPTED) excludes only terminal "not pursuing" states.
iOS equivalent: include applications where
`status != .rejected && status != .archived`.

### `GoalsViewModel` additions

```swift
private(set) var selectedGoal: Goal?
private(set) var matches: [MatchResult] = []
var globalScore: Int { matches.isEmpty ? 0 : matches.map(\.totalScore).reduce(0, +) / matches.count }
var categoryAverages: CategoryScores { /* per-field average across matches, 50 default if empty */ }
var levelDistribution: [(MatchLevel, Int)] { /* count per level, in MatchLevel's declared order */ }
var recommendations: [String] { GoalMatchingEngine.buildRecommendations(goal: selectedGoal, matches: matches) }

func selectGoal(_ goal: Goal?) async  // recomputes matches for the new selection
```

`matches` recomputed by fetching `ApplicationService.shared.fetchAll()`,
filtering to active statuses, mapping through
`GoalMatchingEngine.applicationToJobMatchInput` +
`GoalMatchingEngine.calculateMatch(_:against: selectedGoal)`.

### `GoalService` additions

```swift
func create(_ goal: Goal) async throws -> Goal
func update(_ goal: Goal) async throws -> Goal
func delete(id: UUID) async throws
func deactivateOthers(except id: UUID) async throws  // sets is_active = false on every other goal for this user
```

`GoalFormViewModel.save()` calls `deactivateOthers` first when the saved goal
has `isActive == true`, then `create`/`update`, mirroring the "one active goal"
invariant implied by the web's single `OBJECTIF PRINCIPAL` hero.

## Create/edit form (`GoalFormView` + `GoalFormViewModel`)

Multi-step sheet, same shell pattern as `NewApplicationView`:

1. **Étape 1 — Essentiel**: titre cible (text field), rôles visés (`JTTagField`),
   contrats (multi-select chips from `["CDI", "CDD", "Stage", "Alternance",
   "Freelance", "Mission"]`), actif (toggle bound to `isActive`).
2. **Étape 2 — Critères**: lieux, entreprises ciblées, secteurs (all
   `JTTagField`).
3. **Étape 3 — Mots-clés & objectif perso**: mots-clés voulus, mots-clés
   exclus, niveau d'expérience (all `JTTagField`), date cible (optional
   `DatePicker`), objectif personnel (optional numeric stepper/field,
   "candidatures / mois").

Validation: Step 1 requires a non-empty `targetTitle` or at least one role in
`targetRoles` before advancing.

### `JTTagField` (new, `JobTracker-iOS/DesignSystem/JTTagField.swift`)

Reusable free-text tag input: a text field where pressing return/comma appends
the trimmed, non-empty text as a chip to a bound `[String]`; each chip shows
an "x" button to remove it. Visual style matches `JTFilterChip` (same corner
radius/colors), unselected/neutral tint since these aren't filters.

```swift
struct JTTagField: View {
    let label: String
    @Binding var tags: [String]
    var placeholder: String = "Ajouter…"
}
```

## AI generation (`AIGoalGeneratorView` + `AIGoalGeneratorViewModel`)

Small sheet: one multi-line text field ("Décris ta recherche d'emploi en
quelques phrases…") + "Générer" button (disabled while empty/loading).

```swift
struct GeneratedGoal: Decodable {
    var targetTitle: String?
    var targetRoles: [String]
    var contractTypes: [String]
    var locations: [String]
    var targetCompanies: [String]
    var sectors: [String]
    var keywordsWanted: [String]
    var keywordsExcluded: [String]
    var experienceLevel: [String]
    var scoringPriorities: String?
    var timeline: String?  // "1m" | "3m" | "6m" | "12m" | nil
    var personalTarget: Int?
}

@Observable @MainActor
final class AIGoalGeneratorViewModel {
    private(set) var isGenerating = false
    private(set) var errorMessage: String?
    func generate(from freeText: String) async -> Goal?  // draft Goal, not yet saved
}
```

`generate(from:)` calls `SupabaseManager.shared.client.functions.invoke(
"ai-assistant", ...)` with the same `AIPayload` shape `ATSService` already
uses (`systemPrompt`, `userContent`, `maxTokens: 800`, `json: true`), using
`GOAL_SYSTEM_PROMPT` ported verbatim from `src/lib/ai.ts:163-179` (same exact
French prompt text and JSON schema — `target_title`, `target_roles`,
`contract_types` restricted to the same 6 exact values, `locations`,
`target_companies`, `sectors`, `keywords_wanted`, `keywords_excluded`,
`experience_level`, `scoring_priorities`, `timeline`, `personal_target`).
Malformed/missing fields default to `[]`/`nil` exactly as
`mapGeneratedGoalToDraft` does (`src/lib/goalDraft.ts:36-51`) — never throw on
a partially-valid AI response.

`timeline` → `targetDate`: `targetDateFromOption` ported verbatim
(`src/lib/goalDraft.ts:6-11`) — add 1/3/6/12 months to "now" for
"1m"/"3m"/"6m"/"12m" respectively (default 3 months if `timeline` is present
but unrecognized; `nil` if `timeline` is `nil`).

On success, the resulting draft `Goal` opens `GoalFormView` pre-filled for the
user to review and adjust before saving — the AI flow never saves directly.

## Error handling

- `GoalsViewModel` load/refresh: existing `.loading`/`.loaded`/`.error` states,
  unchanged pattern.
- `AIGoalGeneratorViewModel`: surfaces `errorMessage` inline in the sheet
  (e.g. "ai-assistant" edge function failure, network error) with a retry
  affordance — same dismissible-banner pattern as the Timeline error banner in
  `ApplicationDetailView`.
- `GoalFormViewModel.save()` failures: inline error banner in the form, save
  button re-enabled for retry.

## Testing

- `GoalMatchingEngineTests`: port the existing web test expectations
  (category scores for representative inputs, `levelFor`/`confidenceFor`
  thresholds, excluded-keyword penalty, recommendation rules) as Swift unit
  tests — no UI, no network.
- `GoalFormViewModelTests`: step validation (empty title+roles blocks
  advance), draft → `Goal` mapping.
- AI generation: unit test the `GeneratedGoal` → `Goal` draft mapping
  (`timeline` → `targetDate`, malformed JSON → safe defaults) without hitting
  the real Edge Function — mirrors how `goalDraft.test.ts` tests this on the
  web side.
