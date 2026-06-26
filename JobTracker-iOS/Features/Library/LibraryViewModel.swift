import Foundation

@Observable
@MainActor
final class LibraryViewModel {
    enum LoadState: Equatable {
        case loading
        case loaded
        case error(String)
    }

    private(set) var items: [LibraryItem] = []
    private(set) var state: LoadState = .loading
    private var hasLoaded = false
    var searchText = ""
    var selectedType: LibraryItemType?

    var filteredItems: [LibraryItem] {
        items
            .filter { selectedType == nil || $0.type == selectedType }
            .filter {
                searchText.isEmpty
                    || $0.title.localizedCaseInsensitiveContains(searchText)
                    || $0.organization.localizedCaseInsensitiveContains(searchText)
            }
    }

    var groupedFilteredItems: [(type: LibraryItemType, items: [LibraryItem])] {
        Self.grouped(filteredItems)
    }

    nonisolated static func grouped(_ items: [LibraryItem]) -> [(type: LibraryItemType, items: [LibraryItem])] {
        LibraryItemType.allCases.compactMap { type in
            let group = items.filter { $0.type == type }
            return group.isEmpty ? nil : (type, group)
        }
    }

    nonisolated static func sourceName(for item: LibraryItem, names: [UUID: String]) -> String? {
        guard let id = item.sourceCvId else { return nil }
        return names[id]
    }

    var experienceCount: Int { items.filter { $0.type == .work }.count }
    var educationCount: Int { items.filter { $0.type == .education }.count }
    var skillsCount: Int { Set(items.flatMap(\.skills)).count }

    func load(force: Bool = false) async {
        guard force || !hasLoaded else { return }
        if !hasLoaded {
            state = .loading
        }
        do {
            items = try await LibraryService.shared.fetchAll()
            state = .loaded
            hasLoaded = true
        } catch {
            state = .error(UserFacingError.message(for: error))
        }
    }
}
