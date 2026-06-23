import Foundation
import SwiftUI

@Observable
@MainActor
final class ApplicationsViewModel {
    enum LoadState: Equatable {
        case loading
        case loaded
        case error(String)
    }

    enum SortOption: String, CaseIterable, Identifiable {
        case recent = "Plus récentes"
        case oldest = "Plus anciennes"
        case company = "Entreprise (A-Z)"

        var id: String { rawValue }
    }

    private(set) var applications: [JobApplication] = []
    private(set) var state: LoadState = .loading
    private var hasLoaded = false
    var searchText = ""
    var selectedFilter: ApplicationStatus?
    var sortOption: SortOption = .recent
    var errorMessage: String?
    private(set) var favoriteIDs: Set<UUID> = []

    var filteredApplications: [JobApplication] {
        let filtered = applications
            .filter { selectedFilter == nil || $0.status == selectedFilter }
            .filter {
                searchText.isEmpty
                    || $0.companyName.localizedCaseInsensitiveContains(searchText)
                    || $0.jobTitle.localizedCaseInsensitiveContains(searchText)
            }

        switch sortOption {
        case .recent:
            return filtered.sorted { (lhs: JobApplication, rhs: JobApplication) -> Bool in
                let lhsDate: Date = lhs.appliedAt ?? lhs.createdAt
                let rhsDate: Date = rhs.appliedAt ?? rhs.createdAt
                return lhsDate > rhsDate
            }
        case .oldest:
            return filtered.sorted { (lhs: JobApplication, rhs: JobApplication) -> Bool in
                let lhsDate: Date = lhs.appliedAt ?? lhs.createdAt
                let rhsDate: Date = rhs.appliedAt ?? rhs.createdAt
                return lhsDate < rhsDate
            }
        case .company:
            return filtered.sorted { $0.companyName.localizedStandardCompare($1.companyName) == .orderedAscending }
        }
    }

    var totalCount: Int { applications.count }

    var activeCount: Int {
        applications.filter { $0.status == .applied || $0.status == .interview }.count
    }

    var followUpCount: Int {
        applications.filter { application in
            guard let date = application.nextFollowUpAt else { return false }
            return application.status != .rejected && application.status != .offer && date <= Date()
        }.count
    }

    func count(for status: ApplicationStatus) -> Int {
        applications.filter { $0.status == status }.count
    }

    func load(force: Bool = false) async {
        guard force || !hasLoaded else { return }
        if !hasLoaded {
            state = .loading
        }
        do {
            applications = try await ApplicationService.shared.fetchAll()
            state = .loaded
            hasLoaded = true
        } catch {
            state = .error(UserFacingError.message(for: error))
        }
    }

    func isFavorite(_ application: JobApplication) -> Bool {
        favoriteIDs.contains(application.id)
    }

    func toggleFavorite(_ application: JobApplication) {
        if favoriteIDs.contains(application.id) {
            favoriteIDs.remove(application.id)
        } else {
            favoriteIDs.insert(application.id)
        }
    }

    func applyLocalUpdate(_ application: JobApplication) {
        guard let index = applications.firstIndex(where: { $0.id == application.id }) else { return }
        withAnimation(.snappy(duration: 0.22)) {
            applications[index] = application
        }
    }

    func reject(_ application: JobApplication) async {
        guard let index = applications.firstIndex(where: { $0.id == application.id }) else { return }
        let previous = applications[index]
        var updated = previous
        updated.status = .rejected
        withAnimation(.snappy(duration: 0.22)) {
            applications[index] = updated
        }
        do {
            _ = try await ApplicationService.shared.update(updated)
        } catch {
            withAnimation(.snappy(duration: 0.22)) {
                applications[index] = previous
            }
            errorMessage = UserFacingError.message(for: error)
        }
    }

    func delete(_ application: JobApplication) async {
        guard let index = applications.firstIndex(where: { $0.id == application.id }) else { return }
        let removed = applications[index]
        withAnimation(.snappy(duration: 0.22)) {
            applications.remove(at: index)
        }
        do {
            try await ApplicationService.shared.delete(id: removed.id)
        } catch {
            withAnimation(.snappy(duration: 0.22)) {
                applications.insert(removed, at: index)
            }
            errorMessage = UserFacingError.message(for: error)
        }
    }
}
