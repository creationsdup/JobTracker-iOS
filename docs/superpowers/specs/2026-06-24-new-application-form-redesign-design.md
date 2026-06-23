# JobTracker iOS — New Application Form Redesign (+ AI Import)

## Context

`NewApplicationView.swift` / `NewApplicationViewModel.swift` currently render every field (entreprise, poste, lien, statut, localisation, contrat, salaire, priorité, relance, notes) stacked in one scroll with small boxed fields, icon chips repeated per field, and thin separators — described by the user as heavy, not functional, and visually weak. `CLAUDE.md` calls for a multi-step wizard, but the `step` property on the view model is unused; the form is a single dense screen. This redesign restyles the form (single screen, kept, but airier and grouped) and adds a new capability: an AI-assisted fill, mirroring the web app's job-offer-URL import (`/src/components/applications/JobOfferImporter.tsx`, edge function `ai-assistant`) but surfaced as an explicit IA/Manuelle choice rather than a hidden button.

This is a visual restyle of the creation/edit form plus one new feature (AI import). No change to navigation, to other Applications screens, or to the data model beyond what AI import already covers with existing `JobApplication` fields.

## Goals

- Replace the boxed/icon-per-field/list-separator look with grouped translucent cards, pill-style fields, no per-field icons.
- Add an IA/Manuelle segmented choice at the top of the creation form (create only, not edit) that lets the user paste a job offer URL and have an AI analysis pre-fill company, position, location, contract type, and notes — reusing the existing `ai-assistant` Supabase edge function already called by `ATSService.swift`.
- Keep all existing fields, validation (`canContinueFromStep1`), and save behavior (`ApplicationService.create`/`update`) unchanged — this is additive on top of the current model and service layer.

## Non-goals

- No multi-step wizard (the user explicitly chose one airy single-screen layout over the wizard `CLAUDE.md` describes).
- No change to `ApplicationDetailView`, `ApplicationsListView`, or any other Applications screen.
- No new `JobApplication` field. `companyWebsite` from the AI response is not stored (no corresponding model field).
- No change to edit mode: editing an existing application keeps today's single form, no IA/Manuelle toggle.
- No offline handling beyond today's existing error-message pattern (`UserFacingError.message(for:)`).

## Section 1 — Visual style (applies to both Manuelle and the post-import filled form)

Single scrollable screen, same `JTAppBackground`, same toolbar/close button as today. Content grouped into translucent rounded cards (background `rgba(255,255,255,0.85)`-equivalent, hairline border tinted with `JTColors.primaryNavy` at low opacity, large corner radius ~22pt) — no more `Color.white` opaque `formGroup` box, no more separators between fields:

- **Card "Informations principales":** entreprise, poste, lien de l'offre — each full-width, then statut (creation only) as a fourth full-width row.
- **Card "Détails":** localisation full-width; contrat + salaire as a 2-column grid; priorité as a segmented control (`.pickerStyle(.segmented)`, dark navy selected tint) below the grid, inside the same card.
- **Card "Suivi":** relance toggle, then (if enabled) the date picker, then notes.

Each field within a card is a tinted pill (`JTColors.accentBlue`-tinted background ~`#EAF7FB` equivalent, ~14pt corner radius, ~13/16pt padding) with a small uppercase label in accent blue above the value — no icon, no separate icon chip. Section titles above each card use the existing small uppercase secondary-text label style already used elsewhere (e.g. `JTSectionHeader`-equivalent treatment). Footer buttons ("Annuler" / "Enregistrer") are unchanged in position and behavior.

`formGroup`, `field`, and `menuPicker` helper functions in `NewApplicationView.swift` are replaced by new helpers matching this pill style (e.g. `sectionCard`, `pillField`, `pillMenu`) — implementation plan decides exact naming/reuse against existing `DesignSystem` components (`JTFlatCard`, `JTGlassCard` already exist; neither matches this pill style exactly, so a small new style is added here rather than forcing an existing one).

## Section 2 — IA / Manuelle toggle and AI import flow

Visible only when `viewModel.isEditing == false`. A 2-option segmented control ("✨ IA" / "Manuelle") sits directly under the screen title, always visible.

**Manuelle (can be the initial state or reached by tapping "Manuelle"):** shows the full form from Section 1 immediately, lien de l'offre as a normal free-text pill field like today.

**IA (initial tap, or returning to IA after the form is already filled):** instead of the full form, show only one card — "Lien de l'offre" — containing the URL pill field and a primary button "Analyser l'offre" (disabled while the field is empty). Three states for this card:
- **Idle:** URL field + button as above.
- **Loading:** card content replaced by a centered spinner + "Analyse de l'offre en cours…" text.
- **Result (success):** a distinct gradient-tinted preview card appears (not replacing the URL card — shown below it, URL card collapses back to idle so the user could edit the URL again) showing: company name (bold), position (secondary line), chips for location and contract type (omit a chip if the AI returned `null` for it), a 2-3 sentence notes summary, and two actions: "Modifier l'URL" (clears the preview, refocuses URL field) and "Utiliser ces infos" (primary).
- **Result (error):** an inline red error block below the button: "Impossible d'analyser cette page. Vérifie le lien ou remplis le formulaire manuellement." The user can edit the URL and retry, or switch to "Manuelle" — nothing is blocked.

**On "Utiliser ces infos":** the screen transitions to the same full form as Manuelle (Section 1 layout), with these fields set from the AI response: `companyName` ← `company`, `jobTitle` ← `position`, `location` ← `location` (nil → empty), `contractType` ← `contractType` (nil → empty; non-null values are the raw `CDI`/`CDD`/`STAGE`/`ALTERNANCE` string, stored as-is since `JobApplication.contractType` is a free string, not an enum), `notes` ← `notes`, `offerURL` ← the URL the user analyzed. `status` stays at its default (`.toApply`). Salaire, priorité, relance are left at their current/default values for the user to fill by hand. The IA/Manuelle toggle stays visible and active on "IA".

**Re-running IA after a fill:** tapping "IA" again (whether the form was filled by a previous AI pass or by hand) returns to the URL-input idle card (previous URL pre-filled if one was analyzed before). Confirming a new analysis overwrites only the five AI-covered fields listed above; salaire, priorité, relance, and statut are left untouched. Tapping "Manuelle" while the form is already filled is a no-op visually — it shows the same already-filled form.

## Section 3 — Technical integration

New method added to `ApplicationService` (or a small new `JobOfferImportService` — implementation plan decides based on keeping `ApplicationService` from growing too large) that calls the existing edge function:

```swift
let result: JobOfferAnalysis = try await SupabaseManager.shared.client.functions.invoke(
    "ai-assistant",
    options: FunctionInvokeOptions(
        body: AIPayload(
            systemPrompt: Self.jobOfferSystemPrompt,
            userContent: url,
            maxTokens: 1400,
            json: true
        )
    )
)
```

`jobOfferSystemPrompt` is the French prompt ported verbatim from the web app (`JobOfferImporter.tsx` lines 25-39), requesting strict JSON `{ company, position, location, contractType, notes, companyWebsite }`. A new `JobOfferAnalysis` `Decodable` struct mirrors that shape (`companyWebsite` decoded but discarded — no model field to put it in). The edge function performs the page scraping server-side exactly as it does today for the web app; iOS sends only the URL as `userContent`, same as the existing `ATSService` pattern of delegating all scraping/LLM work to the function.

`NewApplicationViewModel` gains: a `formMode` enum (`.ai`, `.manual`), an `aiURLInput` string, an `aiState` enum (`.idle`, `.loading`, `.result(JobOfferAnalysis)`, `.error(String)`), and an `applyAIResult()` method that writes the five mapped fields and switches `formMode` to reveal the full form (reusing the same bound properties the manual form already writes to — no duplicate state).

## Testing

- `NewApplicationViewModelTests` (new or extended): `applyAIResult()` maps all five fields correctly, leaves salaire/priorité/relance/statut untouched, and handles `null` sub-fields (location/contractType) by leaving the corresponding form field empty rather than crashing or writing literal "null".
- Manual verification in Simulator: full IA flow with a real LinkedIn/company URL (success path), an unreachable/garbage URL (error path + retry), switching IA → Manuelle → IA again after a manual edit (re-analysis overwrite behavior), and edit mode confirming the toggle is absent.
