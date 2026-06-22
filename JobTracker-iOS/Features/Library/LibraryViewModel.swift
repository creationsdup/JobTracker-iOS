import Foundation

@Observable
final class LibraryViewModel {
    enum LoadState: Equatable {
        case loading
        case loaded
        case error(String)
    }

    private(set) var items: [LibraryItem] = []
    private(set) var state: LoadState = .loading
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

    var experienceCount: Int { items.filter { $0.type == .work }.count }
    var educationCount: Int { items.filter { $0.type == .education }.count }
    var skillsCount: Int { Set(items.flatMap(\.skills)).count }

    func load() async {
        state = .loading
        do {
            items = try await LibraryService.shared.fetchAll()
            state = .loaded
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
