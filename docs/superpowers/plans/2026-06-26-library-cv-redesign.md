# Refonte Bibliothèque avec CV — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Réorganiser l'écran Bibliothèque en deux segments (CV / Éléments), ajouter la gestion complète des CV (lister, importer, prévisualiser, partager, changer le statut, supprimer), et relier les éléments à leur CV source.

**Architecture:** Le `LibraryView` actuel (qui mélange conteneur + contenu) est scindé en un conteneur (Picker segmenté + header + recherche) hébergeant deux sous-vues : `CVSectionView` (pilotée par un nouveau `CVListViewModel`) et `ElementsSectionView` (pilotée par le `LibraryViewModel` existant, étendu). La logique réseau CV est ajoutée à `CVService` en miroir du hook web `useCvDocuments`. La logique pure (validation, formatage, filtrage, regroupement, chemins storage) est extraite en fonctions statiques testables.

**Tech Stack:** SwiftUI (iOS 17+, `@Observable`), supabase-swift (Postgrest + Storage), PDFKit + QuickLook (preview), XCTest.

## Global Constraints

- Backend Supabase partagé avec l'app web (project ref `fcclyjaaaiwaoovxduzj`). Toute écriture CV doit rester cohérente avec `src/hooks/useCvDocuments.ts` du repo web.
- Bucket storage : `cv-documents` (privé). Chemin de fichier : `{userId}/{cvId}/{fileName}`.
- `cv_documents.user_id` est un **vrai `uuid`** → filtre table `.eq("user_id", value: userId)` sans lowercasing. Le **chemin storage** doit utiliser `uuidString.lowercased()` (RLS storage compare `auth.uid()::text`).
- Validation fichier : PDF ou DOCX uniquement, taille **max 5 Mo** (`5 * 1024 * 1024`).
- Statut CV : `active` / `to_review` / `archived` (default `to_review` à l'upload).
- Ton score ATS : ≥ 75 succès, ≥ 50 attention, sinon urgent.
- `SessionManager.userId` est de type `UUID?`.
- DesignSystem : utiliser `JTColors`, `JTSpacing`, `JTRadius`, `JTTypography`, `JTLayout`, `JTGlassCard`, `JTEmptyState`, `JTPageHeader`, `JTSearchBar`, `JTPrimaryButton`. Ne pas réintroduire de couleurs/espaces en dur.
- Commande build : `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -30`
- Commande test : `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:'<id>' 2>&1 | tail -30`

---

## File Structure

| Fichier | Responsabilité |
|---------|----------------|
| `Models/CVDocument+UI.swift` *(create)* | Helpers UI purs sur `CVDocument`/`CVStatus`/score + `CVImport` (validation, type, chemin storage). |
| `Core/ServiceError.swift` *(modify)* | Mapper `CVImport.ValidationError` vers des messages FR dans `UserFacingError`. |
| `Services/CVService.swift` *(modify)* | `upload`, `delete`, `updateStatus`, `signedURL` + `storagePath`. |
| `Features/Library/CVListViewModel.swift` *(create)* | État + actions CV (load, import, delete, updateStatus), filtrage pur. |
| `Features/Library/LibraryViewModel.swift` *(modify)* | Regroupement par type + résolution du nom de CV source (fonctions statiques pures). |
| `Features/Library/LibraryView.swift` *(modify)* | Conteneur : Picker segmenté, header, recherche, héberge les sous-vues. |
| `Features/Library/ElementsSectionView.swift` *(create)* | Onglet Éléments : résumé, sections groupées, badge CV source. |
| `Features/Library/CVSectionView.swift` *(create)* | Onglet CV : cartes, import (`fileImporter`), swipe/menu, états. |
| `Features/Library/CVPreviewView.swift` *(create)* | Sheet de preview (download URL signée → PDFKit/QuickLook). |
| `JobTrackerTests/Models/CVDocumentUITests.swift` *(create)* | Tests des helpers purs (validation, formatage, score, chemin). |
| `JobTrackerTests/Features/CVListViewModelTests.swift` *(create)* | Tests du filtrage CV. |
| `JobTrackerTests/Features/LibraryGroupingTests.swift` *(create)* | Tests regroupement + résolution nom CV source. |

---

## Task 1: Helpers UI purs + validation CV

**Files:**
- Create: `JobTracker-iOS/Models/CVDocument+UI.swift`
- Modify: `JobTracker-iOS/Core/ServiceError.swift`
- Test: `JobTrackerTests/Models/CVDocumentUITests.swift`

**Interfaces:**
- Produces:
  - `enum CVScoreTone { case success, warning, danger }` ; `CVScoreTone.init(score: Int)` ; `var color: Color`
  - `extension CVDocument { var formattedSize: String ; var typeIconName: String ; var scoreTone: CVScoreTone? }`
  - `extension CVStatus { var tint: Color ; var textColor: Color }`
  - `enum CVImport { static let maxSizeBytes = 5_242_880 ; enum ValidationError: Error, Equatable { case unsupportedFormat, tooLarge } ; static func validate(fileName:fileSize:) -> ValidationError? ; static func fileType(for:) -> CVFileType }`

- [ ] **Step 1: Write the failing test**

Create `JobTrackerTests/Models/CVDocumentUITests.swift`:

```swift
import XCTest
import SwiftUI
@testable import JobTracker

final class CVDocumentUITests: XCTestCase {
    func testValidateAcceptsPdfAndDocxUnderLimit() {
        XCTAssertNil(CVImport.validate(fileName: "cv.pdf", fileSize: 1_000))
        XCTAssertNil(CVImport.validate(fileName: "CV_Final.DOCX", fileSize: 5_242_880))
    }

    func testValidateRejectsUnsupportedFormat() {
        XCTAssertEqual(CVImport.validate(fileName: "cv.txt", fileSize: 10), .unsupportedFormat)
    }

    func testValidateRejectsTooLarge() {
        XCTAssertEqual(CVImport.validate(fileName: "cv.pdf", fileSize: 5_242_881), .tooLarge)
    }

    func testFileTypeFromName() {
        XCTAssertEqual(CVImport.fileType(for: "a.pdf"), .pdf)
        XCTAssertEqual(CVImport.fileType(for: "a.docx"), .docx)
    }

    func testScoreToneThresholds() {
        XCTAssertEqual(CVScoreTone(score: 80), .success)
        XCTAssertEqual(CVScoreTone(score: 50), .warning)
        XCTAssertEqual(CVScoreTone(score: 49), .danger)
    }

    func testFormattedSizeIsNonEmpty() {
        let cv = CVDocument.sampleForTests(fileSize: 1_500_000)
        XCTAssertFalse(cv.formattedSize.isEmpty)
    }
}

extension CVDocument {
    static func sampleForTests(fileSize: Int = 1000, status: CVStatus = .active, atsScore: Int? = nil, fileType: CVFileType = .pdf, fileName: String = "cv.pdf") -> CVDocument {
        CVDocument(id: UUID(), userId: UUID(), fileName: fileName, filePath: "u/c/\(fileName)", fileType: fileType, fileSize: fileSize, status: status, atsScore: atsScore, createdAt: Date(timeIntervalSince1970: 0), updatedAt: Date(timeIntervalSince1970: 0))
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:'JobTrackerTests/CVDocumentUITests' 2>&1 | tail -30`
Expected: FAIL — `CVImport` / `CVScoreTone` not in scope.

- [ ] **Step 3: Write minimal implementation**

Create `JobTracker-iOS/Models/CVDocument+UI.swift`:

```swift
import SwiftUI

enum CVScoreTone {
    case success, warning, danger

    init(score: Int) {
        if score >= 75 { self = .success }
        else if score >= 50 { self = .warning }
        else { self = .danger }
    }

    var color: Color {
        switch self {
        case .success: JTColors.success
        case .warning: JTColors.warning
        case .danger: JTColors.danger
        }
    }
}

extension CVDocument {
    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: Int64(fileSize), countStyle: .file)
    }

    var typeIconName: String {
        switch fileType {
        case .pdf: "doc.richtext"
        case .docx: "doc.text"
        }
    }

    var scoreTone: CVScoreTone? {
        atsScore.map(CVScoreTone.init(score:))
    }
}

extension CVStatus {
    var tint: Color {
        switch self {
        case .active: JTColors.success.opacity(0.16)
        case .toReview: JTColors.warning.opacity(0.18)
        case .archived: JTColors.borderSoft
        }
    }

    var textColor: Color {
        switch self {
        case .active: JTColors.success
        case .toReview: JTColors.warning
        case .archived: JTColors.textSecondary
        }
    }
}

enum CVImport {
    static let maxSizeBytes = 5_242_880  // 5 Mo

    enum ValidationError: Error, Equatable {
        case unsupportedFormat
        case tooLarge
    }

    static func validate(fileName: String, fileSize: Int) -> ValidationError? {
        let lower = fileName.lowercased()
        guard lower.hasSuffix(".pdf") || lower.hasSuffix(".docx") else { return .unsupportedFormat }
        guard fileSize <= maxSizeBytes else { return .tooLarge }
        return nil
    }

    static func fileType(for fileName: String) -> CVFileType {
        fileName.lowercased().hasSuffix(".pdf") ? .pdf : .docx
    }
}
```

Modify `JobTracker-iOS/Core/ServiceError.swift` — add CV validation messages to `UserFacingError.message(for:)`, inserting before the `nsError` block:

```swift
        if let validation = error as? CVImport.ValidationError {
            switch validation {
            case .unsupportedFormat:
                return "Format non supporté — PDF ou DOCX uniquement."
            case .tooLarge:
                return "Fichier trop lourd (max 5 Mo)."
            }
        }
```

- [ ] **Step 4: Run test to verify it passes**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:'JobTrackerTests/CVDocumentUITests' 2>&1 | tail -30`
Expected: PASS (6 tests).

- [ ] **Step 5: Commit**

```bash
git add JobTracker-iOS/Models/CVDocument+UI.swift JobTracker-iOS/Core/ServiceError.swift JobTrackerTests/Models/CVDocumentUITests.swift
git commit -m "feat(library): CV UI helpers + import validation"
```

---

## Task 2: Étendre CVService (upload / delete / updateStatus / signedURL)

**Files:**
- Modify: `JobTracker-iOS/Services/CVService.swift`
- Test: `JobTrackerTests/Models/CVDocumentUITests.swift` (ajout d'un test sur le chemin storage)

**Interfaces:**
- Consumes: `CVImport.validate`, `CVImport.fileType`, `SessionManager.shared.userId`, `SupabaseManager.shared.client`.
- Produces:
  - `static func storagePath(userId: UUID, cvId: UUID, fileName: String) -> String`
  - `func upload(fileURL: URL) async throws -> CVDocument`
  - `func delete(_ cv: CVDocument) async throws`
  - `func updateStatus(_ cv: CVDocument, to status: CVStatus) async throws -> CVDocument`
  - `func signedURL(for cv: CVDocument) async throws -> URL`

- [ ] **Step 1: Write the failing test**

Append to `JobTrackerTests/Models/CVDocumentUITests.swift`:

```swift
    func testStoragePathLowercasesIdsAndKeepsFileName() {
        let user = UUID(uuidString: "AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA")!
        let cv = UUID(uuidString: "BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB")!
        let path = CVService.storagePath(userId: user, cvId: cv, fileName: "Mon CV.pdf")
        XCTAssertEqual(path, "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa/bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb/Mon CV.pdf")
    }
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:'JobTrackerTests/CVDocumentUITests/testStoragePathLowercasesIdsAndKeepsFileName' 2>&1 | tail -30`
Expected: FAIL — `storagePath` not a member of `CVService`.

- [ ] **Step 3: Write minimal implementation**

Replace `JobTracker-iOS/Services/CVService.swift` with:

```swift
import Foundation
import Supabase

@MainActor
final class CVService {
    static let shared = CVService()

    private init() {}

    private static let bucket = "cv-documents"

    private var table: PostgrestQueryBuilder {
        SupabaseManager.shared.client.from("cv_documents")
    }

    private var storage: StorageFileApi {
        SupabaseManager.shared.client.storage.from(Self.bucket)
    }

    func fetchAll() async throws -> [CVDocument] {
        guard let userId = await SessionManager.shared.userId else { throw ServiceError.notAuthenticated }
        return try await table
            .select()
            .eq("user_id", value: userId)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    static func storagePath(userId: UUID, cvId: UUID, fileName: String) -> String {
        "\(userId.uuidString.lowercased())/\(cvId.uuidString.lowercased())/\(fileName)"
    }

    func upload(fileURL: URL) async throws -> CVDocument {
        guard let userId = await SessionManager.shared.userId else { throw ServiceError.notAuthenticated }

        let fileName = fileURL.lastPathComponent
        let scoped = fileURL.startAccessingSecurityScopedResource()
        defer { if scoped { fileURL.stopAccessingSecurityScopedResource() } }

        let data = try Data(contentsOf: fileURL)
        if let validationError = CVImport.validate(fileName: fileName, fileSize: data.count) {
            throw validationError
        }

        let cvId = UUID()
        let fileType = CVImport.fileType(for: fileName)
        let path = Self.storagePath(userId: userId, cvId: cvId, fileName: fileName)
        let contentType = fileType == .pdf
            ? "application/pdf"
            : "application/vnd.openxmlformats-officedocument.wordprocessingml.document"

        try await storage.upload(path, data: data, options: FileOptions(contentType: contentType))

        struct NewCV: Encodable {
            let id: UUID
            let user_id: UUID
            let file_name: String
            let file_path: String
            let file_type: String
            let file_size: Int
            let status: String
        }

        do {
            return try await table
                .insert(NewCV(
                    id: cvId,
                    user_id: userId,
                    file_name: fileName,
                    file_path: path,
                    file_type: fileType.rawValue,
                    file_size: data.count,
                    status: CVStatus.toReview.rawValue
                ))
                .select()
                .single()
                .execute()
                .value
        } catch {
            try? await storage.remove(paths: [path])
            throw error
        }
    }

    func delete(_ cv: CVDocument) async throws {
        try await table.delete().eq("id", value: cv.id).execute()
        // Best-effort : le fichier peut déjà être absent, ne pas bloquer la suppression de la fiche.
        try? await storage.remove(paths: [cv.filePath])
    }

    func updateStatus(_ cv: CVDocument, to status: CVStatus) async throws -> CVDocument {
        struct StatusUpdate: Encodable {
            let status: String
            let updated_at: String
        }
        let now = ISO8601DateFormatter().string(from: Date())
        return try await table
            .update(StatusUpdate(status: status.rawValue, updated_at: now))
            .eq("id", value: cv.id)
            .select()
            .single()
            .execute()
            .value
    }

    func signedURL(for cv: CVDocument) async throws -> URL {
        try await storage.createSignedURL(path: cv.filePath, expiresIn: 300)
    }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:'JobTrackerTests/CVDocumentUITests' 2>&1 | tail -30`
Expected: PASS (7 tests). Si le compilateur ne trouve pas `StorageFileApi`/`FileOptions`, ajouter `import Storage` en plus de `import Supabase`.

- [ ] **Step 5: Commit**

```bash
git add JobTracker-iOS/Services/CVService.swift JobTrackerTests/Models/CVDocumentUITests.swift
git commit -m "feat(library): CVService upload/delete/updateStatus/signedURL"
```

---

## Task 3: CVListViewModel

**Files:**
- Create: `JobTracker-iOS/Features/Library/CVListViewModel.swift`
- Test: `JobTrackerTests/Features/CVListViewModelTests.swift`

**Interfaces:**
- Consumes: `CVService.shared`, `CVDocument`, `CVStatus`, `UserFacingError`.
- Produces:
  - `enum LoadState: Equatable { case loading, loaded, error(String) }`
  - `static func filter(_ docs: [CVDocument], searchText: String) -> [CVDocument]`
  - `var documents: [CVDocument]`, `var state: LoadState`, `var searchText: String`, `var actionError: String?`
  - `func load(force: Bool) async`, `func importCV(from url: URL) async`, `func delete(_ cv: CVDocument) async`, `func setStatus(_ cv: CVDocument, to status: CVStatus) async`
  - `var filtered: [CVDocument]`

- [ ] **Step 1: Write the failing test**

Create `JobTrackerTests/Features/CVListViewModelTests.swift`:

```swift
import XCTest
@testable import JobTracker

@MainActor
final class CVListViewModelTests: XCTestCase {
    private func docs() -> [CVDocument] {
        [
            .sampleForTests(fileName: "CV Data Engineer.pdf"),
            .sampleForTests(fileName: "Lettre Airbus.docx"),
            .sampleForTests(fileName: "cv_pmo.pdf"),
        ]
    }

    func testFilterEmptyReturnsAll() {
        XCTAssertEqual(CVListViewModel.filter(docs(), searchText: "").count, 3)
    }

    func testFilterMatchesFileNameCaseInsensitive() {
        let result = CVListViewModel.filter(docs(), searchText: "cv")
        XCTAssertEqual(result.count, 2)
    }

    func testFilterNoMatch() {
        XCTAssertTrue(CVListViewModel.filter(docs(), searchText: "thales").isEmpty)
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:'JobTrackerTests/CVListViewModelTests' 2>&1 | tail -30`
Expected: FAIL — `CVListViewModel` not in scope.

- [ ] **Step 3: Write minimal implementation**

Create `JobTracker-iOS/Features/Library/CVListViewModel.swift`:

```swift
import Foundation
import UIKit

@Observable
@MainActor
final class CVListViewModel {
    enum LoadState: Equatable {
        case loading
        case loaded
        case error(String)
    }

    private(set) var documents: [CVDocument] = []
    private(set) var state: LoadState = .loading
    private var hasLoaded = false
    var searchText = ""
    var actionError: String?

    var filtered: [CVDocument] { Self.filter(documents, searchText: searchText) }

    static func filter(_ docs: [CVDocument], searchText: String) -> [CVDocument] {
        guard !searchText.isEmpty else { return docs }
        return docs.filter { $0.fileName.localizedCaseInsensitiveContains(searchText) }
    }

    func load(force: Bool = false) async {
        guard force || !hasLoaded else { return }
        if !hasLoaded { state = .loading }
        do {
            documents = try await CVService.shared.fetchAll()
            state = .loaded
            hasLoaded = true
        } catch {
            state = .error(UserFacingError.message(for: error))
        }
    }

    func importCV(from url: URL) async {
        do {
            let cv = try await CVService.shared.upload(fileURL: url)
            documents.insert(cv, at: 0)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } catch {
            actionError = UserFacingError.message(for: error)
        }
    }

    func delete(_ cv: CVDocument) async {
        do {
            try await CVService.shared.delete(cv)
            documents.removeAll { $0.id == cv.id }
        } catch {
            actionError = UserFacingError.message(for: error)
        }
    }

    func setStatus(_ cv: CVDocument, to status: CVStatus) async {
        do {
            let updated = try await CVService.shared.updateStatus(cv, to: status)
            if let index = documents.firstIndex(where: { $0.id == updated.id }) {
                documents[index] = updated
            }
        } catch {
            actionError = UserFacingError.message(for: error)
        }
    }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:'JobTrackerTests/CVListViewModelTests' 2>&1 | tail -30`
Expected: PASS (3 tests).

- [ ] **Step 5: Commit**

```bash
git add JobTracker-iOS/Features/Library/CVListViewModel.swift JobTrackerTests/Features/CVListViewModelTests.swift
git commit -m "feat(library): CVListViewModel"
```

---

## Task 4: LibraryViewModel — regroupement par type + nom CV source

**Files:**
- Modify: `JobTracker-iOS/Features/Library/LibraryViewModel.swift`
- Test: `JobTrackerTests/Features/LibraryGroupingTests.swift`

**Interfaces:**
- Produces:
  - `static func grouped(_ items: [LibraryItem]) -> [(type: LibraryItemType, items: [LibraryItem])]` (ordre `LibraryItemType.allCases`, types vides omis)
  - `static func sourceName(for item: LibraryItem, names: [UUID: String]) -> String?`
  - `var groupedFilteredItems: [(type: LibraryItemType, items: [LibraryItem])]`

- [ ] **Step 1: Write the failing test**

Create `JobTrackerTests/Features/LibraryGroupingTests.swift`:

```swift
import XCTest
@testable import JobTracker

final class LibraryGroupingTests: XCTestCase {
    private func item(_ type: LibraryItemType, sourceCvId: UUID? = nil) -> LibraryItem {
        LibraryItem(id: UUID(), userId: UUID(), type: type, title: "T", organization: "O", location: nil, startDate: Date(timeIntervalSince1970: 0), endDate: nil, current: true, description: nil, skills: [], subsection: nil, sourceCvId: sourceCvId, createdAt: Date(timeIntervalSince1970: 0))
    }

    func testGroupedKeepsTypeOrderAndOmitsEmpty() {
        let items = [item(.education), item(.work), item(.work)]
        let groups = LibraryViewModel.grouped(items)
        XCTAssertEqual(groups.map(\.type), [.work, .education])
        XCTAssertEqual(groups[0].items.count, 2)
    }

    func testSourceNameResolvesFromMap() {
        let cvId = UUID()
        let names = [cvId: "CV Data.pdf"]
        XCTAssertEqual(LibraryViewModel.sourceName(for: item(.work, sourceCvId: cvId), names: names), "CV Data.pdf")
        XCTAssertNil(LibraryViewModel.sourceName(for: item(.work), names: names))
        XCTAssertNil(LibraryViewModel.sourceName(for: item(.work, sourceCvId: UUID()), names: names))
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:'JobTrackerTests/LibraryGroupingTests' 2>&1 | tail -30`
Expected: FAIL — `grouped` / `sourceName` not members of `LibraryViewModel`.

- [ ] **Step 3: Write minimal implementation**

Add to `LibraryViewModel` (in `JobTracker-iOS/Features/Library/LibraryViewModel.swift`), after `filteredItems`:

```swift
    var groupedFilteredItems: [(type: LibraryItemType, items: [LibraryItem])] {
        Self.grouped(filteredItems)
    }

    static func grouped(_ items: [LibraryItem]) -> [(type: LibraryItemType, items: [LibraryItem])] {
        LibraryItemType.allCases.compactMap { type in
            let group = items.filter { $0.type == type }
            return group.isEmpty ? nil : (type, group)
        }
    }

    static func sourceName(for item: LibraryItem, names: [UUID: String]) -> String? {
        guard let id = item.sourceCvId else { return nil }
        return names[id]
    }
```

- [ ] **Step 4: Run test to verify it passes**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:'JobTrackerTests/LibraryGroupingTests' 2>&1 | tail -30`
Expected: PASS (2 tests).

- [ ] **Step 5: Commit**

```bash
git add JobTracker-iOS/Features/Library/LibraryViewModel.swift JobTrackerTests/Features/LibraryGroupingTests.swift
git commit -m "feat(library): group elements by type + resolve source CV name"
```

---

## Task 5: ElementsSectionView (extraction du contenu Éléments)

**Files:**
- Create: `JobTracker-iOS/Features/Library/ElementsSectionView.swift`
- Modify: `JobTracker-iOS/Features/Library/LibraryView.swift` (extraction temporaire — finalisée Task 7)

**Interfaces:**
- Consumes: `LibraryViewModel`, `LibraryViewModel.grouped`, `LibraryViewModel.sourceName`, `JTGlassCard`, `JTEmptyState`.
- Produces: `struct ElementsSectionView: View` avec `init(viewModel: LibraryViewModel, cvNames: [UUID: String])`.

This task moves the existing Éléments rendering (summary, item cards) into its own view, grouped by type, with a source-CV badge. The container wiring happens in Task 7; here we only build the view and verify it compiles.

- [ ] **Step 1: Create the view**

Create `JobTracker-iOS/Features/Library/ElementsSectionView.swift`:

```swift
import SwiftUI

struct ElementsSectionView: View {
    let viewModel: LibraryViewModel
    let cvNames: [UUID: String]

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: JTLayout.sectionSpacing) {
            summaryRow

            if viewModel.filteredItems.isEmpty {
                JTEmptyState(
                    iconName: "books.vertical",
                    title: "Aucun élément",
                    message: "Importe un CV pour en extraire automatiquement tes expériences."
                )
                .frame(maxWidth: .infinity)
            } else {
                ForEach(viewModel.groupedFilteredItems, id: \.type) { group in
                    VStack(alignment: .leading, spacing: JTSpacing.s) {
                        HStack {
                            Text(group.type.displayName)
                                .font(JTTypography.sectionTitle)
                                .foregroundStyle(JTColors.textPrimary)
                            Spacer()
                            Text("\(group.items.count)")
                                .font(JTTypography.caption)
                                .foregroundStyle(JTColors.textSecondary)
                        }
                        ForEach(group.items) { item in
                            LibraryItemCard(
                                item: item,
                                sourceCVName: LibraryViewModel.sourceName(for: item, names: cvNames),
                                dateFormatter: Self.dateFormatter
                            )
                        }
                    }
                }
            }
        }
    }

    private var summaryRow: some View {
        HStack(spacing: JTSpacing.m) {
            summaryStat(value: viewModel.experienceCount, label: "Expériences", tint: JTColors.sky.opacity(0.35), valueColor: JTColors.accentCyanDark)
            summaryStat(value: viewModel.educationCount, label: "Formations", tint: JTColors.success.opacity(0.16), valueColor: JTColors.success)
            summaryStat(value: viewModel.skillsCount, label: "Compétences", tint: JTColors.amber.opacity(0.18), valueColor: JTColors.warning)
        }
    }

    private func summaryStat(value: Int, label: String, tint: Color, valueColor: Color) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(JTTypography.statValue)
                .foregroundStyle(valueColor)
            Text(label)
                .font(JTTypography.caption)
                .foregroundStyle(JTColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, JTSpacing.s)
        .background(tint, in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
    }
}

private struct LibraryItemCard: View {
    let item: LibraryItem
    let sourceCVName: String?
    let dateFormatter: DateFormatter

    var body: some View {
        JTGlassCard {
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
                        .foregroundStyle(JTColors.accentCyan)
                        .padding(.horizontal, JTSpacing.s)
                        .padding(.vertical, 4)
                        .background(JTColors.chipBackground, in: Capsule())
                }

                Text(dateRangeText)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.textSecondary)

                if let sourceCVName {
                    Label("Extrait de \(sourceCVName)", systemImage: "doc.richtext")
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.accentCyanDark)
                        .padding(.horizontal, JTSpacing.s)
                        .padding(.vertical, 4)
                        .background(JTColors.chipBackground, in: Capsule())
                }

                if !item.skills.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: JTSpacing.xs) {
                            ForEach(item.skills, id: \.self) { skill in
                                Text(skill)
                                    .font(JTTypography.caption)
                                    .foregroundStyle(JTColors.primaryNavy)
                                    .padding(.horizontal, JTSpacing.s)
                                    .padding(.vertical, 4)
                                    .background(JTColors.chipBackground, in: Capsule())
                            }
                        }
                    }
                }
            }
        }
    }

    private var dateRangeText: String {
        let start = dateFormatter.string(from: item.startDate)
        let end = item.current ? "aujourd'hui" : item.endDate.map(dateFormatter.string) ?? ""
        return end.isEmpty ? start : "\(start) — \(end)"
    }
}
```

- [ ] **Step 2: Run the build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -30`
Expected: BUILD SUCCEEDED (la nouvelle vue compile ; elle n'est pas encore référencée — c'est attendu).

- [ ] **Step 3: Commit**

```bash
git add JobTracker-iOS/Features/Library/ElementsSectionView.swift
git commit -m "feat(library): ElementsSectionView grouped by type with source-CV badge"
```

---

## Task 6: CVPreviewView (sheet de prévisualisation)

**Files:**
- Create: `JobTracker-iOS/Features/Library/CVPreviewView.swift`

**Interfaces:**
- Consumes: `CVDocument`, `CVService.shared.signedURL(for:)`, PDFKit, QuickLook.
- Produces: `struct CVPreviewView: View` avec `init(cv: CVDocument)`.

Downloads the file from the 5-min signed URL to a temp file, then renders PDF via PDFKit and DOCX via QuickLook. Shows loading and error states.

- [ ] **Step 1: Create the view**

Create `JobTracker-iOS/Features/Library/CVPreviewView.swift`:

```swift
import SwiftUI
import PDFKit
import QuickLook

struct CVPreviewView: View {
    let cv: CVDocument

    @State private var localURL: URL?
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if let errorMessage {
                    JTEmptyState(
                        iconName: "exclamationmark.triangle",
                        title: "Aperçu indisponible",
                        message: errorMessage
                    )
                    .padding()
                } else if let localURL {
                    switch cv.fileType {
                    case .pdf:
                        PDFKitView(url: localURL)
                            .ignoresSafeArea(edges: .bottom)
                    case .docx:
                        QuickLookView(url: localURL)
                            .ignoresSafeArea(edges: .bottom)
                    }
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle(cv.fileName)
            .navigationBarTitleDisplayMode(.inline)
            .task { await download() }
        }
    }

    private func download() async {
        guard localURL == nil else { return }
        do {
            let signed = try await CVService.shared.signedURL(for: cv)
            let (data, _) = try await URLSession.shared.data(from: signed)
            let temp = FileManager.default.temporaryDirectory.appendingPathComponent(cv.fileName)
            try data.write(to: temp, options: .atomic)
            localURL = temp
        } catch {
            errorMessage = UserFacingError.message(for: error)
        }
    }
}

private struct PDFKitView: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.document = PDFDocument(url: url)
        return view
    }
    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document == nil { uiView.document = PDFDocument(url: url) }
    }
}

private struct QuickLookView: UIViewControllerRepresentable {
    let url: URL

    func makeCoordinator() -> Coordinator { Coordinator(url: url) }

    func makeUIViewController(context: Context) -> QLPreviewController {
        let controller = QLPreviewController()
        controller.dataSource = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: QLPreviewController, context: Context) {
        context.coordinator.url = url
        controller.reloadData()
    }

    final class Coordinator: NSObject, QLPreviewControllerDataSource {
        var url: URL
        init(url: URL) { self.url = url }
        func numberOfPreviewItems(in controller: QLPreviewController) -> Int { 1 }
        func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
            url as NSURL
        }
    }
}
```

- [ ] **Step 2: Run the build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -30`
Expected: BUILD SUCCEEDED.

- [ ] **Step 3: Commit**

```bash
git add JobTracker-iOS/Features/Library/CVPreviewView.swift
git commit -m "feat(library): CV preview sheet (PDFKit + QuickLook)"
```

---

## Task 7: CVSectionView (cartes, import, swipe/menu, états)

**Files:**
- Create: `JobTracker-iOS/Features/Library/CVSectionView.swift`

**Interfaces:**
- Consumes: `CVListViewModel`, `CVDocument` UI helpers, `CVPreviewView`, `JTGlassCard`, `JTEmptyState`, `JTPrimaryButton`.
- Produces: `struct CVSectionView: View` avec `init(viewModel: CVListViewModel)`. Expose un bouton « Importer » via `@State private var showImporter`.

- [ ] **Step 1: Create the view**

Create `JobTracker-iOS/Features/Library/CVSectionView.swift`:

```swift
import SwiftUI
import UniformTypeIdentifiers

struct CVSectionView: View {
    @Bindable var viewModel: CVListViewModel

    @State private var showImporter = false
    @State private var previewCV: CVDocument?
    @State private var pendingDelete: CVDocument?
    @State private var shareURL: URL?

    private static let docxType = UTType(filenameExtension: "docx") ?? .data

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy"
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: JTSpacing.m) {
            JTPrimaryButton(title: "Importer un CV") { showImporter = true }

            if viewModel.filtered.isEmpty {
                JTEmptyState(
                    iconName: "doc.badge.plus",
                    title: "Aucun CV",
                    message: "Importe ton premier CV (PDF ou DOCX) pour le retrouver ici.",
                    actionTitle: "Importer",
                    action: { showImporter = true }
                )
                .frame(maxWidth: .infinity)
            } else {
                ForEach(viewModel.filtered) { cv in
                    CVCard(cv: cv, dateFormatter: Self.dateFormatter)
                        .contentShape(Rectangle())
                        .onTapGesture { previewCV = cv }
                        .contextMenu { menu(for: cv) }
                }
            }
        }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [.pdf, Self.docxType],
            allowsMultipleSelection: false
        ) { result in
            if case let .success(urls) = result, let url = urls.first {
                Task { await viewModel.importCV(from: url) }
            }
        }
        .sheet(item: $previewCV) { CVPreviewView(cv: $0) }
        .sheet(item: shareItem) { item in ShareSheet(url: item.url) }
        .confirmationDialog(
            "Supprimer ce CV ?",
            isPresented: deleteDialogBinding,
            titleVisibility: .visible
        ) {
            Button("Supprimer", role: .destructive) {
                if let cv = pendingDelete { Task { await viewModel.delete(cv) } }
            }
            Button("Annuler", role: .cancel) {}
        }
        .alert("Action impossible", isPresented: actionErrorBinding) {
            Button("OK", role: .cancel) { viewModel.actionError = nil }
        } message: {
            Text(viewModel.actionError ?? "")
        }
    }

    @ViewBuilder
    private func menu(for cv: CVDocument) -> some View {
        Button { previewCV = cv } label: { Label("Prévisualiser", systemImage: "eye") }
        Button { Task { await share(cv) } } label: { Label("Partager", systemImage: "square.and.arrow.up") }
        Menu {
            ForEach(CVStatus.allCases) { status in
                Button(status.displayName) { Task { await viewModel.setStatus(cv, to: status) } }
            }
        } label: { Label("Changer le statut", systemImage: "tag") }
        Button(role: .destructive) { pendingDelete = cv } label: { Label("Supprimer", systemImage: "trash") }
    }

    private func share(_ cv: CVDocument) async {
        do {
            let signed = try await CVService.shared.signedURL(for: cv)
            let (data, _) = try await URLSession.shared.data(from: signed)
            let temp = FileManager.default.temporaryDirectory.appendingPathComponent(cv.fileName)
            try data.write(to: temp, options: .atomic)
            shareURL = temp
        } catch {
            viewModel.actionError = UserFacingError.message(for: error)
        }
    }

    // MARK: - Bindings

    private var deleteDialogBinding: Binding<Bool> {
        Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } })
    }

    private var actionErrorBinding: Binding<Bool> {
        Binding(get: { viewModel.actionError != nil }, set: { if !$0 { viewModel.actionError = nil } })
    }

    private struct ShareItem: Identifiable { let id = UUID(); let url: URL }

    private var shareItem: Binding<ShareItem?> {
        Binding(
            get: { shareURL.map { ShareItem(url: $0) } },
            set: { if $0 == nil { shareURL = nil } }
        )
    }
}

private struct CVCard: View {
    let cv: CVDocument
    let dateFormatter: DateFormatter

    var body: some View {
        JTGlassCard {
            HStack(spacing: JTSpacing.m) {
                Image(systemName: cv.typeIconName)
                    .font(.title2)
                    .foregroundStyle(JTColors.accentCyanDark)
                    .frame(width: 40)

                VStack(alignment: .leading, spacing: 4) {
                    Text(cv.fileName)
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.textPrimary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Text("\(cv.formattedSize) · \(dateFormatter.string(from: cv.createdAt))")
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                    HStack(spacing: JTSpacing.s) {
                        Text(cv.status.displayName)
                            .font(JTTypography.caption.weight(.semibold))
                            .foregroundStyle(cv.status.textColor)
                            .padding(.horizontal, JTSpacing.s)
                            .padding(.vertical, 4)
                            .background(cv.status.tint, in: Capsule())
                        if let score = cv.atsScore, let tone = cv.scoreTone {
                            Text("ATS \(score)")
                                .font(JTTypography.caption.weight(.semibold))
                                .foregroundStyle(tone.color)
                                .padding(.horizontal, JTSpacing.s)
                                .padding(.vertical, 4)
                                .background(tone.color.opacity(0.16), in: Capsule())
                        }
                    }
                }
                Spacer(minLength: 0)
            }
        }
    }
}

private struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
```

- [ ] **Step 2: Run the build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -30`
Expected: BUILD SUCCEEDED.

- [ ] **Step 3: Commit**

```bash
git add JobTracker-iOS/Features/Library/CVSectionView.swift
git commit -m "feat(library): CVSectionView (cards, import, share, status, delete)"
```

---

## Task 8: LibraryView conteneur (Picker segmenté) + wiring

**Files:**
- Modify: `JobTracker-iOS/Features/Library/LibraryView.swift`

**Interfaces:**
- Consumes: `CVListViewModel`, `LibraryViewModel`, `CVSectionView`, `ElementsSectionView`, `JTPageHeader`, `JTSearchBar`.

This task replaces the body of `LibraryView` with the segmented container, loads both ViewModels, and wires the shared search bar to the active segment. The old `LibraryItemCard` and Éléments rendering already moved to `ElementsSectionView` in Task 5 — remove the now-dead code.

- [ ] **Step 1: Replace LibraryView**

Replace the entire contents of `JobTracker-iOS/Features/Library/LibraryView.swift` with:

```swift
import SwiftUI

struct LibraryView: View {
    enum Segment: String, CaseIterable, Identifiable {
        case cv = "CV"
        case elements = "Éléments"
        var id: String { rawValue }
    }

    @State private var segment: Segment = .cv
    @State private var cvViewModel = CVListViewModel()
    @State private var elementsViewModel = LibraryViewModel()

    var body: some View {
        NavigationStack {
            content
                .background(JTAppBackground())
                .navigationBarTitleDisplayMode(.inline)
                .task {
                    await cvViewModel.load()
                    await elementsViewModel.load()
                }
                .refreshable {
                    await cvViewModel.load(force: true)
                    await elementsViewModel.load(force: true)
                }
                .animation(.snappy(duration: 0.25), value: segment)
                .animation(.snappy(duration: 0.25), value: cvViewModel.state)
                .animation(.snappy(duration: 0.25), value: elementsViewModel.state)
        }
    }

    @ViewBuilder
    private var content: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: JTLayout.sectionSpacing) {
                JTPageHeader(title: "Bibliothèque")

                Picker("Segment", selection: $segment) {
                    ForEach(Segment.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)

                JTSearchBar(text: searchBinding, prompt: searchPrompt)

                switch segment {
                case .cv:
                    cvContent
                case .elements:
                    elementsContent
                }
            }
            .padding(.horizontal, JTLayout.screenHorizontalPadding)
            .padding(.top, JTLayout.screenTopPadding)
            .padding(.bottom, JTLayout.contentBottomClearance)
        }
        .scrollIndicators(.hidden)
    }

    @ViewBuilder
    private var cvContent: some View {
        switch cvViewModel.state {
        case .loading:
            ProgressView().frame(maxWidth: .infinity).padding(.top, JTSpacing.xl)
        case .error(let message):
            JTEmptyState(
                iconName: "exclamationmark.triangle",
                title: "Impossible de charger les CV",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await cvViewModel.load(force: true) } }
            )
        case .loaded:
            CVSectionView(viewModel: cvViewModel)
        }
    }

    @ViewBuilder
    private var elementsContent: some View {
        switch elementsViewModel.state {
        case .loading:
            ProgressView().frame(maxWidth: .infinity).padding(.top, JTSpacing.xl)
        case .error(let message):
            JTEmptyState(
                iconName: "exclamationmark.triangle",
                title: "Impossible de charger la bibliothèque",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await elementsViewModel.load(force: true) } }
            )
        case .loaded:
            ElementsSectionView(
                viewModel: elementsViewModel,
                cvNames: Dictionary(uniqueKeysWithValues: cvViewModel.documents.map { ($0.id, $0.fileName) })
            )
        }
    }

    private var searchBinding: Binding<String> {
        switch segment {
        case .cv:
            return Binding(get: { cvViewModel.searchText }, set: { cvViewModel.searchText = $0 })
        case .elements:
            return Binding(get: { elementsViewModel.searchText }, set: { elementsViewModel.searchText = $0 })
        }
    }

    private var searchPrompt: String {
        segment == .cv ? "Rechercher un CV" : "Rechercher une expérience, une formation"
    }
}

#Preview {
    LibraryView()
}
```

- [ ] **Step 2: Run the build**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -30`
Expected: BUILD SUCCEEDED. Si une erreur signale `searchText` non `var`/inaccessible sur `LibraryViewModel`, vérifier qu'il est bien déclaré `var searchText` (public dans le module) — c'est le cas dans l'existant.

- [ ] **Step 3: Run the full unit-test suite**

Run: `xcodebuild test -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -30`
Expected: TEST SUCCEEDED — tous les tests passent (anciens + CVDocumentUITests, CVListViewModelTests, LibraryGroupingTests).

- [ ] **Step 4: Commit**

```bash
git add JobTracker-iOS/Features/Library/LibraryView.swift
git commit -m "feat(library): segmented CV/Éléments container"
```

---

## Task 9: Vérification manuelle sur simulateur

**Files:** aucun (validation).

- [ ] **Step 1: Lancer l'app**

Run: `xcodebuild build -project JobTracker.xcodeproj -scheme JobTracker -destination 'platform=iOS Simulator,name=iPhone 17' 2>&1 | tail -5` puis lancer via Xcode ou `xcrun simctl`.

- [ ] **Step 2: Checklist manuelle**

Vérifier dans l'onglet Bibliothèque :
- [ ] Le Picker bascule CV ↔ Éléments avec animation.
- [ ] Onglet CV : la liste charge les CV existants (ou empty state si aucun).
- [ ] « Importer un CV » ouvre le `fileImporter` ; importer un PDF < 5 Mo ajoute une carte ; un fichier non supporté ou > 5 Mo affiche l'alerte d'erreur.
- [ ] Tap sur une carte CV ouvre l'aperçu plein écran (PDF lisible).
- [ ] Menu contextuel : Partager ouvre le ShareSheet ; Changer le statut met à jour la pill ; Supprimer (après confirmation) retire la carte.
- [ ] Onglet Éléments : éléments groupés par type avec compteur ; badge « Extrait de … » présent quand `sourceCvId` correspond à un CV chargé.
- [ ] Pull-to-refresh recharge les deux segments.
- [ ] Recherche filtre le segment actif.

- [ ] **Step 3: Commit (si ajustements)**

```bash
git add -A
git commit -m "chore(library): manual verification fixes"
```

---

## Self-Review

**Spec coverage:**
- Structure segmentée CV/Éléments → Task 8. ✅
- CVService upload/delete/updateStatus/signedURL (miroir web, chemin storage lowercased, validation 5 Mo) → Tasks 1–2. ✅
- Onglet CV : cartes (icône, taille, date, pill statut, score ATS), import fileImporter, preview, share, statut, delete, empty state → Tasks 6–7. ✅
- Onglet Éléments : résumé conservé, regroupement par type, badge CV source, lecture seule → Tasks 4–5. ✅
- États loading/loaded/empty/error/refreshing → Tasks 3, 8. ✅
- Ton score (≥75/≥50) → Task 1. ✅

**Placeholder scan:** Aucun TODO/TBD ; tout le code est fourni intégralement.

**Type consistency:** `CVListViewModel.filter`, `LibraryViewModel.grouped`/`sourceName`, `CVService.storagePath`/`upload`/`delete`/`updateStatus`/`signedURL`, `CVImport.validate`/`fileType`, `CVScoreTone(score:)`, `CVDocument.formattedSize`/`typeIconName`/`scoreTone`, `CVStatus.tint`/`textColor` — noms cohérents entre définition (Tasks 1–4) et usage (Tasks 5–8). `CVDocument.sampleForTests` défini en Task 1, réutilisé en Task 3.
