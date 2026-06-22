import Foundation

@Observable
final class ApplicationsViewModel {
    enum LoadState: Equatable {
        case loading
        case loaded
        case error(String)
    }

    private(set) var applications: [JobApplication] = []
    private(set) var state: LoadState = .loading
    var searchText = ""
    var selectedFilter: ApplicationStatus?
    var errorMessage: String?

    var filteredApplications: [JobApplication] {
        applications
            .filter { selectedFilter == nil || $0.status == selectedFilter }
            .filter {
                searchText.isEmpty
                    || $0.companyName.localizedCaseInsensitiveContains(searchText)
                    || $0.jobTitle.localizedCaseInsensitiveContains(searchText)
            }
    }

    func load() async {
        state = .loading
        do {
            applications = try await ApplicationService.shared.fetchAll()
            state = .loaded
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    func reject(_ application: JobApplication) async {
        guard let index = applications.firstIndex(where: { $0.id == application.id }) else { return }
        let previous = applications[index]
        var updated = previous
        updated.status = .rejected
        applications[index] = updated
        do {
            _ = try await ApplicationService.shared.update(updated)
        } catch {
            applications[index] = previous
            errorMessage = error.localizedDescription
        }
    }

    func delete(_ application: JobApplication) async {
        guard let index = applications.firstIndex(where: { $0.id == application.id }) else { return }
        let removed = applications.remove(at: index)
        do {
            try await ApplicationService.shared.delete(id: removed.id)
        } catch {
            applications.insert(removed, at: index)
            errorMessage = error.localizedDescription
        }
    }
}
