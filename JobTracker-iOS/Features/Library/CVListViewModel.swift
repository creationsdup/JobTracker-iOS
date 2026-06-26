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
