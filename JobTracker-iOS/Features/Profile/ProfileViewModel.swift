import Foundation

@Observable
final class ProfileViewModel {
    enum LoadState: Equatable {
        case loading
        case loaded
        case error(String)
    }

    private(set) var profile: UserProfile?
    private(set) var state: LoadState = .loading
    var isSigningOut = false

    func load() async {
        state = .loading
        do {
            profile = try await ProfileService.shared.fetchCurrent()
            state = .loaded
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    func signOut() async {
        isSigningOut = true
        defer { isSigningOut = false }
        try? await AuthManager.shared.signOut()
    }
}
