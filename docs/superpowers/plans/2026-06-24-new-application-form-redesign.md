# New Application Form Redesign (+ AI Import) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Restyle `NewApplicationView` from a dense, boxed/icon-per-field single form into airy translucent-card sections, and add an IA/Manuelle choice that lets the user paste a job-offer URL and have an AI analysis (reusing the existing `ai-assistant` Supabase edge function) pre-fill company, position, location, contract type, and notes before landing on the same editable form Manuelle uses.

**Architecture:** A new `JobOfferImportService` (mirrors `ATSService`'s edge-function-invoke pattern) does the AI call and JSON decode. `NewApplicationViewModel` gains a small state machine (`FormMode`, `AIImportState`, `hasFilledForm`) driving which content `NewApplicationView` shows — unchanged for editing, a 2-screen flow (URL import → filled form) for creation. The view's field/card rendering is restyled in place; no new DesignSystem files, no model/table changes.

**Tech Stack:** SwiftUI, `@Observable` view models, Supabase Swift SDK (`functions.invoke`), XCTest.

## Global Constraints

- Editing an existing application (`viewModel.isEditing == true`) never shows the IA/Manuelle toggle or the import flow — full form only, exactly as it behaves today.
- No new `JobApplication` field. `companyWebsite` from the AI response is decoded but not stored anywhere.
- `contractType` stays a free string on `JobApplication` (no enum) — AI-returned values (`CDI`/`CDD`/`STAGE`/`ALTERNANCE`) are stored as-is.
- Confirming a new AI analysis overwrites only `companyName`, `jobTitle`, `location`, `contractType`, `notes`, `offerURL` — `salary`, `priority`, `nextFollowUpAt`, `status` are never touched by AI import.
- Build/test command: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -40` (build) and the same with `test -only-testing:JobTrackerTests/<TestClass>` (tests).

---

## File Structure

- **Create** `JobTracker-iOS/Services/JobOfferImportService.swift` — `JobOfferAnalysis` decodable model + `JobOfferImportService.shared.analyze(url:)`, calling the shared `ai-assistant` edge function with the ported French system prompt.
- **Create** `JobTrackerTests/Services/JobOfferAnalysisTests.swift` — decode tests for `JobOfferAnalysis` (pure JSON → model, no network).
- **Modify** `JobTracker-iOS/Features/Applications/NewApplicationViewModel.swift` — add `FormMode`, `AIImportState`, `aiURLInput`, `aiState`, `hasFilledForm`, `startAIImport()`, `applyAIResult(_:)`, `resetAIToIdle()`.
- **Modify** `JobTrackerTests/Features/NewApplicationViewModelTests.swift` — add tests for the new state machine and field-mapping behavior.
- **Modify** `JobTracker-iOS/Features/Applications/NewApplicationView.swift` — restyle existing sections into pill-style cards; add the IA/Manuelle toggle and the three AI-import sub-screens (idle/loading, result preview, error).

---

### Task 1: `JobOfferAnalysis` model + decode tests

**Files:**
- Create: `JobTracker-iOS/Services/JobOfferImportService.swift`
- Test: `JobTrackerTests/Services/JobOfferAnalysisTests.swift`

**Interfaces:**
- Produces: `struct JobOfferAnalysis: Decodable { let company: String; let position: String; let location: String?; let contractType: String?; let notes: String?; let companyWebsite: String? }` — consumed by Task 3 (`NewApplicationViewModel`) and Task 2 (`JobOfferImportService.analyze`).

- [ ] **Step 1: Write the failing decode tests**

Create `JobTrackerTests/Services/JobOfferAnalysisTests.swift`:

```swift
import XCTest
@testable import JobTracker

final class JobOfferAnalysisTests: XCTestCase {
    func testDecodesFullResponse() throws {
        let json = """
        {
          "company": "Decathlon",
          "position": "Chargé de gouvernance de projets innovants",
          "location": "Lille",
          "contractType": "CDI",
          "notes": "Decathlon recrute pour piloter des projets innovants.",
          "companyWebsite": "decathlon.com"
        }
        """.data(using: .utf8)!

        let result = try JSONDecoder().decode(JobOfferAnalysis.self, from: json)

        XCTAssertEqual(result.company, "Decathlon")
        XCTAssertEqual(result.position, "Chargé de gouvernance de projets innovants")
        XCTAssertEqual(result.location, "Lille")
        XCTAssertEqual(result.contractType, "CDI")
        XCTAssertEqual(result.notes, "Decathlon recrute pour piloter des projets innovants.")
        XCTAssertEqual(result.companyWebsite, "decathlon.com")
    }

    func testDecodesNullOptionalFields() throws {
        let json = """
        {
          "company": "Decathlon",
          "position": "Chargé de gouvernance de projets innovants",
          "location": null,
          "contractType": null,
          "notes": null,
          "companyWebsite": null
        }
        """.data(using: .utf8)!

        let result = try JSONDecoder().decode(JobOfferAnalysis.self, from: json)

        XCTAssertEqual(result.company, "Decathlon")
        XCTAssertNil(result.location)
        XCTAssertNil(result.contractType)
        XCTAssertNil(result.notes)
        XCTAssertNil(result.companyWebsite)
    }
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:JobTrackerTests/JobOfferAnalysisTests 2>&1 | tail -40`
Expected: FAIL — "cannot find type 'JobOfferAnalysis' in scope" (build error).

- [ ] **Step 3: Create `JobOfferImportService.swift` with the model**

Create `JobTracker-iOS/Services/JobOfferImportService.swift`:

```swift
import Foundation
import Supabase

struct JobOfferAnalysis: Decodable {
    let company: String
    let position: String
    let location: String?
    let contractType: String?
    let notes: String?
    let companyWebsite: String?
}

final class JobOfferImportService {
    static let shared = JobOfferImportService()

    private init() {}

    private struct AIPayload: Encodable {
        let systemPrompt: String
        let userContent: String
        let maxTokens: Int
        let json: Bool
    }

    /// Ported verbatim from the web app's JobOfferImporter.tsx (lines 25-39) so both
    /// clients get the same extraction behavior from the shared "ai-assistant" edge function.
    private static let systemPrompt = """
    Tu es un assistant qui analyse des offres d'emploi.
    Le texte fourni est soit le contenu extrait d'une page d'offre d'emploi, soit (si l'extraction a échoué) une simple URL — dans ce dernier cas, infère les informations les plus probables à partir de l'URL.
    Le texte peut aussi contenir une liste de "Domaines liés trouvés sur la page" : si présente, identifie lequel correspond le plus probablement au site officiel de l'entreprise (pas un réseau social, pas un outil de candidature tiers type Workday/Greenhouse/Lever sauf s'il n'y a pas d'autre option).
    Extrait les informations clés de l'offre fournie.
    Réponds UNIQUEMENT avec un JSON valide, sans markdown ni texte autour.
    Format attendu :
    {
      "company": "string",
      "position": "string",
      "location": "string | null",
      "contractType": "CDI" | "CDD" | "STAGE" | "ALTERNANCE" | null,
      "notes": "string (résumé court de 2-3 phrases de l'offre)",
      "companyWebsite": "string | null (domaine du site officiel de l'entreprise, ex: \\"decathlon.com\\", ou null si non identifiable)"
    }
    Pour "contractType", utilise UNIQUEMENT une de ces 4 valeurs exactes, ou null si le type de contrat n'est pas mentionné dans l'offre. N'invente jamais d'autre valeur.
    """

    func analyze(url: String) async throws -> JobOfferAnalysis {
        try await SupabaseManager.shared.client.functions.invoke(
            "ai-assistant",
            options: FunctionInvokeOptions(
                body: AIPayload(
                    systemPrompt: Self.systemPrompt,
                    userContent: url,
                    maxTokens: 1400,
                    json: true
                )
            )
        )
    }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:JobTrackerTests/JobOfferAnalysisTests 2>&1 | tail -40`
Expected: PASS (2 tests).

- [ ] **Step 5: Commit**

```bash
git add JobTracker-iOS/Services/JobOfferImportService.swift JobTrackerTests/Services/JobOfferAnalysisTests.swift
git commit -m "Add JobOfferImportService for AI-assisted offer URL parsing"
```

---

### Task 2: `NewApplicationViewModel` state machine + field mapping

**Files:**
- Modify: `JobTracker-iOS/Features/Applications/NewApplicationViewModel.swift`
- Test: `JobTrackerTests/Features/NewApplicationViewModelTests.swift`

**Interfaces:**
- Consumes: `JobOfferImportService.shared.analyze(url: String) async throws -> JobOfferAnalysis` (Task 1).
- Produces: `viewModel.formMode: NewApplicationViewModel.FormMode` (`.ai`, `.manual`), `viewModel.aiState: NewApplicationViewModel.AIImportState` (`.idle`, `.loading`, `.result(JobOfferAnalysis)`, `.error(String)`), `viewModel.hasFilledForm: Bool`, `viewModel.aiURLInput: String`, `func startAIImport() async`, `func applyAIResult(_ result: JobOfferAnalysis)`, `func resetAIToIdle()` — all consumed by Task 3 (`NewApplicationView`).

- [ ] **Step 1: Write the failing tests**

Add to `JobTrackerTests/Features/NewApplicationViewModelTests.swift` (inside the existing `NewApplicationViewModelTests` class, after `testStepOneValidationTrimsWhitespace`):

```swift
    func testNewApplicationDefaultsToAIMode() {
        let viewModel = NewApplicationViewModel()

        XCTAssertEqual(viewModel.formMode, .ai)
        XCTAssertFalse(viewModel.hasFilledForm)
    }

    func testEditingModeSkipsAIModeEntirely() {
        let application = JobApplication(
            id: UUID(),
            userId: UUID(),
            companyName: "Airbus",
            jobTitle: "PMO Innovation",
            status: .interview,
            priority: .high,
            location: nil,
            contractType: nil,
            salary: nil,
            offerURL: nil,
            appliedAt: nil,
            nextFollowUpAt: nil,
            notes: nil,
            createdAt: Date(timeIntervalSince1970: 0),
            updatedAt: Date(timeIntervalSince1970: 0)
        )

        let viewModel = NewApplicationViewModel(application: application)

        XCTAssertEqual(viewModel.formMode, .manual)
    }

    func testApplyAIResultMapsFieldsAndLeavesOthersUntouched() {
        let viewModel = NewApplicationViewModel()
        viewModel.salary = "50k€"
        viewModel.priority = .high
        viewModel.aiURLInput = "https://example.com/offer/123"

        let result = JobOfferAnalysis(
            company: "Decathlon",
            position: "Chargé de gouvernance de projets innovants",
            location: "Lille",
            contractType: "CDI",
            notes: "Résumé de l'offre.",
            companyWebsite: "decathlon.com"
        )

        viewModel.applyAIResult(result)

        XCTAssertEqual(viewModel.companyName, "Decathlon")
        XCTAssertEqual(viewModel.jobTitle, "Chargé de gouvernance de projets innovants")
        XCTAssertEqual(viewModel.location, "Lille")
        XCTAssertEqual(viewModel.contractType, "CDI")
        XCTAssertEqual(viewModel.notes, "Résumé de l'offre.")
        XCTAssertEqual(viewModel.offerURL, "https://example.com/offer/123")
        XCTAssertTrue(viewModel.hasFilledForm)
        // Untouched by AI:
        XCTAssertEqual(viewModel.salary, "50k€")
        XCTAssertEqual(viewModel.priority, .high)
    }

    func testApplyAIResultTreatsNullOptionalFieldsAsEmptyStrings() {
        let viewModel = NewApplicationViewModel()
        viewModel.aiURLInput = "https://example.com/offer/123"

        let result = JobOfferAnalysis(
            company: "Decathlon",
            position: "Chargé de gouvernance de projets innovants",
            location: nil,
            contractType: nil,
            notes: nil,
            companyWebsite: nil
        )

        viewModel.applyAIResult(result)

        XCTAssertEqual(viewModel.location, "")
        XCTAssertEqual(viewModel.contractType, "")
        XCTAssertEqual(viewModel.notes, "")
    }

    func testResetAIToIdleClearsResultButKeepsURLAndFormValues() {
        let viewModel = NewApplicationViewModel()
        viewModel.aiURLInput = "https://example.com/offer/123"
        viewModel.applyAIResult(JobOfferAnalysis(
            company: "Decathlon",
            position: "Chargé de gouvernance",
            location: "Lille",
            contractType: "CDI",
            notes: "Résumé.",
            companyWebsite: nil
        ))

        viewModel.resetAIToIdle()

        XCTAssertFalse(viewModel.hasFilledForm)
        XCTAssertEqual(viewModel.aiURLInput, "https://example.com/offer/123")
        XCTAssertEqual(viewModel.companyName, "Decathlon")
        switch viewModel.aiState {
        case .idle: break
        default: XCTFail("Expected .idle, got \(viewModel.aiState)")
        }
    }
```

Add `import` if needed (none — `JobOfferAnalysis` is already visible via `@testable import JobTracker`).

- [ ] **Step 2: Run tests to verify they fail**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:JobTrackerTests/NewApplicationViewModelTests 2>&1 | tail -60`
Expected: FAIL — "value of type 'NewApplicationViewModel' has no member 'formMode'" (build error).

- [ ] **Step 3: Implement the state machine on `NewApplicationViewModel`**

In `JobTracker-iOS/Features/Applications/NewApplicationViewModel.swift`, add right after the `@Observable @MainActor final class NewApplicationViewModel {` opening brace's existing stored properties (after `var notes = ""` and before `var isSaving = false`):

```swift
    enum FormMode: Equatable {
        case ai
        case manual
    }

    enum AIImportState {
        case idle
        case loading
        case result(JobOfferAnalysis)
        case error(String)
    }

    var formMode: FormMode
    var aiURLInput = ""
    var aiState: AIImportState = .idle
    var hasFilledForm = false
```

Update `init` to set `formMode` based on editing mode — replace:

```swift
    init(application: JobApplication? = nil) {
        existingApplication = application
        guard let application else { return }
```

with:

```swift
    init(application: JobApplication? = nil) {
        existingApplication = application
        formMode = application == nil ? .ai : .manual
        guard let application else { return }
```

Add the three new methods at the end of the class, right before the closing brace (after `cleanOptional`):

```swift
    func startAIImport() async {
        let trimmed = aiURLInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        aiState = .loading
        do {
            let result = try await JobOfferImportService.shared.analyze(url: trimmed)
            aiState = .result(result)
        } catch {
            aiState = .error("Impossible d'analyser cette page. Vérifie le lien ou remplis le formulaire manuellement.")
        }
    }

    func applyAIResult(_ result: JobOfferAnalysis) {
        companyName = result.company
        jobTitle = result.position
        location = result.location ?? ""
        contractType = result.contractType ?? ""
        notes = result.notes ?? ""
        offerURL = aiURLInput.trimmingCharacters(in: .whitespacesAndNewlines)
        hasFilledForm = true
    }

    func resetAIToIdle() {
        aiState = .idle
        hasFilledForm = false
    }
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:JobTrackerTests/NewApplicationViewModelTests 2>&1 | tail -60`
Expected: PASS (all tests in the class, old and new).

- [ ] **Step 5: Commit**

```bash
git add JobTracker-iOS/Features/Applications/NewApplicationViewModel.swift JobTrackerTests/Features/NewApplicationViewModelTests.swift
git commit -m "Add IA import state machine to NewApplicationViewModel"
```

---

### Task 3: Restyle `NewApplicationView` + wire the IA/Manuelle flow

**Files:**
- Modify: `JobTracker-iOS/Features/Applications/NewApplicationView.swift`

**Interfaces:**
- Consumes: everything from Task 2 (`formMode`, `aiURLInput`, `aiState`, `hasFilledForm`, `startAIImport()`, `applyAIResult(_:)`, `resetAIToIdle()`), plus existing `NewApplicationViewModel` fields (`companyName`, `jobTitle`, `offerURL`, `status`, `location`, `contractType`, `salary`, `priority`, `nextFollowUpAt`, `notes`, `isEditing`, `isSaving`, `canContinueFromStep1`, `errorMessage`, `save()`).
- Produces: no new public surface — this is the screen's only consumer.

This task is UI-only (no unit tests apply to SwiftUI body composition in this codebase — verified by build + manual Simulator check, matching the project's existing convention for view-layer changes).

- [ ] **Step 1: Replace the view body and helpers**

Replace the entire contents of `JobTracker-iOS/Features/Applications/NewApplicationView.swift` with:

```swift
import SwiftUI

struct NewApplicationView: View {
    @State private var viewModel: NewApplicationViewModel
    @Environment(\.dismiss) private var dismiss
    var onSaved: ((JobApplication) -> Void)?

    init(application: JobApplication? = nil, onSaved: ((JobApplication) -> Void)? = nil) {
        _viewModel = State(initialValue: NewApplicationViewModel(application: application))
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: JTSpacing.l) {
                        header

                        if !viewModel.isEditing {
                            modeToggle
                        }

                        if viewModel.isEditing || viewModel.formMode == .manual || viewModel.hasFilledForm {
                            applicationForm
                        } else {
                            aiImportCard
                        }

                        if let errorMessage = viewModel.errorMessage {
                            errorCard(errorMessage)
                        }
                    }
                    .padding(.horizontal, JTLayout.screenHorizontalPadding)
                    .padding(.top, JTSpacing.m)
                    .padding(.bottom, JTSpacing.m)
                }
                .scrollIndicators(.hidden)

                if viewModel.isEditing || viewModel.formMode == .manual || viewModel.hasFilledForm {
                    footerButtons
                }
            }
            .background(JTAppBackground())
            .navigationTitle(viewModel.isEditing ? "Modifier" : "Ajouter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundStyle(JTColors.primaryNavy)
                    .accessibilityLabel("Fermer")
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(viewModel.isEditing ? "Modifier la candidature" : "Nouvelle candidature")
                .font(JTTypography.pageTitle)
                .foregroundStyle(JTColors.textPrimary)
            Text(viewModel.isEditing ? "Mets à jour la fiche de cette candidature." : "Renseigne la fiche complète en une seule fois.")
                .font(JTTypography.caption)
                .foregroundStyle(JTColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - IA / Manuelle toggle

    private var modeToggle: some View {
        HStack(spacing: 4) {
            modeButton(title: "✨ IA", isActive: viewModel.formMode == .ai) {
                viewModel.formMode = .ai
                viewModel.resetAIToIdle()
            }
            modeButton(title: "Manuelle", isActive: viewModel.formMode == .manual) {
                viewModel.formMode = .manual
            }
        }
        .padding(4)
        .background(JTColors.sky.opacity(0.25), in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
    }

    private func modeButton(title: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(JTTypography.cardTitle)
                .frame(maxWidth: .infinity, minHeight: 40)
                .foregroundStyle(isActive ? Color.white : JTColors.textSecondary)
        }
        .background(isActive ? JTColors.primaryNavy : Color.clear, in: RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous))
        .buttonStyle(.jtPressable)
    }

    // MARK: - AI import card

    private var aiImportCard: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            sectionLabel("Lien de l'offre")
            JTGlassCard {
                VStack(spacing: JTSpacing.s) {
                    switch viewModel.aiState {
                    case .idle, .error:
                        pillField(label: "URL DE L'OFFRE", text: $viewModel.aiURLInput, prompt: "https://", keyboardType: .URL)
                        Button {
                            Task { await viewModel.startAIImport() }
                        } label: {
                            Text("Analyser l'offre")
                                .font(JTTypography.cardTitle)
                                .foregroundStyle(Color.white)
                                .frame(maxWidth: .infinity, minHeight: 48)
                        }
                        .background(JTColors.primaryNavy, in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
                        .buttonStyle(.jtPressable)
                        .disabled(viewModel.aiURLInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                        if case .error(let message) = viewModel.aiState {
                            aiErrorBlock(message)
                        }
                    case .loading:
                        VStack(spacing: JTSpacing.s) {
                            ProgressView()
                            Text("Analyse de l'offre en cours…")
                                .font(JTTypography.caption)
                                .foregroundStyle(JTColors.textSecondary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 90)
                    case .result(let analysis):
                        aiResultPreview(analysis)
                    }
                }
            }
        }
    }

    private func aiResultPreview(_ analysis: JobOfferAnalysis) -> some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            Text("✨ SUGGESTION IA")
                .font(JTTypography.eyebrow)
                .foregroundStyle(JTColors.accentCyanDark)
            Text(analysis.company)
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)
            Text(analysis.position)
                .font(JTTypography.body)
                .foregroundStyle(JTColors.textSecondary)

            HStack(spacing: JTSpacing.s) {
                if let location = analysis.location, !location.isEmpty {
                    infoChip("📍 \(location)")
                }
                if let contractType = analysis.contractType, !contractType.isEmpty {
                    infoChip("📄 \(contractType)")
                }
            }

            if let notes = analysis.notes, !notes.isEmpty {
                Text(notes)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.textSecondary)
            }

            HStack(spacing: JTSpacing.s) {
                JTSecondaryButton(title: "Modifier l'URL") {
                    viewModel.resetAIToIdle()
                }
                JTPrimaryButton(title: "Utiliser ces infos") {
                    viewModel.applyAIResult(analysis)
                }
            }
        }
    }

    private func infoChip(_ text: String) -> some View {
        Text(text)
            .font(JTTypography.caption.weight(.semibold))
            .foregroundStyle(JTColors.primaryNavy)
            .padding(.horizontal, JTSpacing.s)
            .padding(.vertical, 6)
            .background(JTColors.sky.opacity(0.25), in: Capsule())
    }

    private func aiErrorBlock(_ message: String) -> some View {
        HStack(alignment: .top, spacing: JTSpacing.s) {
            Image(systemName: "exclamationmark.triangle.fill")
            Text(message)
        }
        .font(JTTypography.caption)
        .foregroundStyle(JTColors.dangerText)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(JTSpacing.s)
        .background(JTColors.danger.opacity(0.1), in: RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous))
    }

    // MARK: - Full form (Manuelle, and IA after a result is applied)

    private var applicationForm: some View {
        VStack(alignment: .leading, spacing: JTSpacing.l) {
            VStack(alignment: .leading, spacing: JTSpacing.s) {
                sectionLabel("Informations principales")
                JTGlassCard {
                    VStack(spacing: JTSpacing.s) {
                        pillField(label: "ENTREPRISE", text: $viewModel.companyName, prompt: "Nom de l'entreprise")
                        pillField(label: "POSTE", text: $viewModel.jobTitle, prompt: "Intitulé du poste")
                        pillField(label: "LIEN DE L'OFFRE", text: $viewModel.offerURL, prompt: "https://", keyboardType: .URL)

                        if !viewModel.isEditing {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("STATUT")
                                    .font(JTTypography.eyebrow)
                                    .foregroundStyle(JTColors.accentCyanDark)
                                Picker("Statut", selection: $viewModel.status) {
                                    ForEach(ApplicationStatus.allCases) { status in
                                        Text(status.displayName).tag(status)
                                    }
                                }
                                .pickerStyle(.menu)
                                .tint(JTColors.textPrimary)
                            }
                            .padding(JTSpacing.s)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(JTColors.sky.opacity(0.18), in: RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous))
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: JTSpacing.s) {
                sectionLabel("Détails")
                JTGlassCard {
                    VStack(spacing: JTSpacing.s) {
                        pillField(label: "LOCALISATION", text: $viewModel.location, prompt: "Ville, remote...")

                        HStack(spacing: JTSpacing.s) {
                            pillField(label: "CONTRAT", text: $viewModel.contractType, prompt: "CDI, alternance...")
                            pillField(label: "SALAIRE", text: $viewModel.salary, prompt: "Fourchette ou montant")
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("PRIORITÉ")
                                .font(JTTypography.eyebrow)
                                .foregroundStyle(JTColors.accentCyanDark)
                            Picker("Priorité", selection: $viewModel.priority) {
                                ForEach(ApplicationPriority.allCases) { priority in
                                    Text(priority.displayName).tag(priority)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: JTSpacing.s) {
                sectionLabel("Suivi")
                JTGlassCard {
                    VStack(alignment: .leading, spacing: JTSpacing.s) {
                        Toggle(
                            "Programmer une relance",
                            isOn: Binding(
                                get: { viewModel.nextFollowUpAt != nil },
                                set: { viewModel.nextFollowUpAt = $0 ? Date() : nil }
                            )
                        )
                        .font(JTTypography.body.weight(.semibold))
                        .tint(JTColors.primaryNavy)

                        if viewModel.nextFollowUpAt != nil {
                            DatePicker(
                                "Date de relance",
                                selection: Binding(
                                    get: { viewModel.nextFollowUpAt ?? Date() },
                                    set: { viewModel.nextFollowUpAt = $0 }
                                ),
                                displayedComponents: .date
                            )
                            .font(JTTypography.body)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("NOTES INTERNES")
                                .font(JTTypography.eyebrow)
                                .foregroundStyle(JTColors.accentCyanDark)
                            TextEditor(text: $viewModel.notes)
                                .frame(minHeight: 98)
                                .scrollContentBackground(.hidden)
                                .scrollIndicators(.hidden)
                        }
                        .padding(JTSpacing.s)
                        .background(JTColors.sky.opacity(0.18), in: RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous))
                    }
                }
            }
        }
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(JTTypography.eyebrow)
            .textCase(.uppercase)
            .foregroundStyle(JTColors.textSecondary)
    }

    private func pillField(label: String, text: Binding<String>, prompt: String, keyboardType: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(JTTypography.eyebrow)
                .foregroundStyle(JTColors.accentCyanDark)
            TextField(prompt, text: text)
                .font(JTTypography.body)
                .foregroundStyle(JTColors.textPrimary)
                .keyboardType(keyboardType)
                .textInputAutocapitalization(keyboardType == .URL ? .never : .sentences)
                .autocorrectionDisabled(keyboardType == .URL)
        }
        .padding(JTSpacing.s)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(JTColors.sky.opacity(0.18), in: RoundedRectangle(cornerRadius: JTRadius.sm, style: .continuous))
    }

    private var footerButtons: some View {
        HStack(spacing: JTSpacing.m) {
            Button("Annuler") {
                dismiss()
            }
            .font(JTTypography.body.weight(.semibold))
            .foregroundStyle(JTColors.primaryNavy)
            .frame(minHeight: 44)

            Button {
                Task {
                    if let savedApplication = await viewModel.save() {
                        dismiss()
                        onSaved?(savedApplication)
                    }
                }
            } label: {
                Text(viewModel.isSaving ? "Enregistrement..." : "Enregistrer")
                    .font(JTTypography.body.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .background(JTColors.primaryNavy, in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
            .buttonStyle(.jtPressable)
            .disabled(viewModel.isSaving || !viewModel.canContinueFromStep1)
            .opacity(viewModel.isSaving || !viewModel.canContinueFromStep1 ? 0.55 : 1)
        }
        .padding(.horizontal, JTSpacing.m)
        .padding(.top, 6)
        .padding(.bottom, JTSpacing.s)
        .background(JTColors.appBackground)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(JTColors.borderSoft.opacity(0.8))
                .frame(height: 1)
        }
    }

    private func errorCard(_ message: String) -> some View {
        HStack(spacing: JTSpacing.s) {
            Image(systemName: "exclamationmark.triangle.fill")
            Text(message)
        }
        .font(JTTypography.caption)
        .foregroundStyle(JTColors.dangerText)
        .padding(JTSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(JTColors.danger.opacity(0.1), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

#Preview {
    NewApplicationView()
}
```

- [ ] **Step 2: Build to verify it compiles**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -40`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 3: Run the full test suite to confirm no regressions**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -60`
Expected: `** TEST SUCCEEDED **`, all suites pass.

- [ ] **Step 4: Manual verification in Simulator**

Launch the app in the iPhone 17 simulator, open "Nouvelle candidature":
- Confirm the IA/Manuelle toggle shows, defaulting to IA, with only the "Lien de l'offre" card visible.
- Type a URL and tap "Analyser l'offre" — confirm the loading state, then either the result preview (real network call to a real job posting URL) or the error block (if offline/invalid URL).
- Tap "Utiliser ces infos" on a successful result — confirm the full form appears pre-filled (entreprise/poste/localisation/contrat/notes/lien), with salaire/priorité/relance untouched, and the toggle still shows "IA" active.
- Tap "Manuelle" — confirm the same filled form shows (no change). Tap "IA" again — confirm it returns to the URL-input idle card with the previous URL still in the field.
- Tap "Manuelle" directly from a fresh sheet (without ever using IA) — confirm the full empty form shows immediately, lien de l'offre is a plain text field.
- Open "Modifier" on an existing application — confirm no toggle appears, full form shows directly, save/cancel behave as before.
- Visually confirm cards read as translucent rounded pill-grouped sections (no per-field icons, no row separators) matching the approved mockup style.

- [ ] **Step 5: Commit**

```bash
git add JobTracker-iOS/Features/Applications/NewApplicationView.swift
git commit -m "Restyle NewApplicationView with pill cards and wire IA/Manuelle import flow"
```

## Spec coverage check

- Visual style (translucent cards, pill fields, no icons, no separators) — Task 3.
- IA/Manuelle toggle, create-only — Task 3 (`!viewModel.isEditing` guard) + Task 2 (`formMode` defaulting).
- Three AI sub-states (idle/loading, result, error) — Task 2 (`AIImportState`) + Task 3 (`aiImportCard`).
- Field mapping on confirm, untouched fields — Task 2 (`applyAIResult`, tested).
- Re-running IA resets to idle, keeps URL and untouched fields — Task 2 (`resetAIToIdle`, tested) + Task 3 (toggle button wiring).
- Edge function reuse (`ai-assistant`, ported system prompt) — Task 1.
- Testing section from the spec — Task 1 (decode tests), Task 2 (state machine tests), Task 3 (manual Simulator pass, since no existing convention unit-tests SwiftUI view bodies in this codebase).
