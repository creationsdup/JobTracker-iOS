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
}
