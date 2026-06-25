import Foundation

@Observable
@MainActor
final class ProfileViewModel {
    enum LoadState: Equatable {
        case loading
        case loaded
        case error(String)
    }

    private(set) var profile: UserProfile?
    private(set) var applications: [JobApplication] = []
    private(set) var state: LoadState = .loading
    private var hasLoaded = false
    var isSigningOut = false
    var isDeletingAccount = false
    var deleteErrorMessage: String?

    var totalApplications: Int { applications.count }

    var activeApplications: Int {
        applications.filter { $0.status == .applied || $0.status == .interview }.count
    }

    var interviewCount: Int {
        applications.filter { $0.status == .interview }.count
    }

    var offerCount: Int {
        applications.filter { $0.status == .offer }.count
    }

    var responseRate: Int {
        guard !applications.isEmpty else { return 0 }
        let responded = applications.filter { $0.status == .interview || $0.status == .offer || $0.status == .rejected }.count
        return Int((Double(responded) / Double(applications.count) * 100).rounded())
    }

    var pipelineCounts: [(status: ApplicationStatus, count: Int)] {
        ApplicationStatus.allCases.map { status in
            (status, applications.filter { $0.status == status }.count)
        }
    }

    func load(force: Bool = false) async {
        guard force || !hasLoaded else { return }
        if !hasLoaded {
            state = .loading
        }
        do {
            async let loadedProfile = ProfileService.shared.fetchCurrent()
            async let loadedApplications = ApplicationService.shared.fetchAll()
            profile = try await loadedProfile
            applications = (try? await loadedApplications) ?? []
            state = .loaded
            hasLoaded = true
        } catch {
            state = .error(UserFacingError.message(for: error))
        }
    }

    func signOut() async {
        isSigningOut = true
        defer { isSigningOut = false }
        try? await AuthManager.shared.signOut()
        clearLocalState()
    }

    /// Returns `true` once the account has been deleted and the session cleared.
    func deleteAccount() async -> Bool {
        deleteErrorMessage = nil
        isDeletingAccount = true
        defer { isDeletingAccount = false }
        do {
            try await AuthManager.shared.deleteAccount()
            clearLocalState()
            return true
        } catch {
            deleteErrorMessage = UserFacingError.message(for: error)
            return false
        }
    }

    /// Clears in-memory data and device-only preferences so nothing leaks to the next
    /// user on a shared device. Synced data lives on the backend and is reloaded on sign-in.
    private func clearLocalState() {
        profile = nil
        applications = []
        hasLoaded = false
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: JTPreferenceKey.showApplicationStatusBar)
        defaults.removeObject(forKey: "dashboard.kpiDisplayMode")
    }
}
