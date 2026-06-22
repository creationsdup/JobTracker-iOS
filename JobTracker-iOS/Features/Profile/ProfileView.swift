import SwiftUI

struct ProfileView: View {
    @State private var viewModel = ProfileViewModel()

    var body: some View {
        NavigationStack {
            content
                .background(JTColors.appBackground)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar(.hidden, for: .tabBar)
                .task { await viewModel.load() }
                .refreshable { await viewModel.load() }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .error(let message):
            JTEmptyState(
                iconName: "exclamationmark.triangle",
                title: "Impossible de charger le profil",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await viewModel.load() } }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded:
            if let profile = viewModel.profile {
                loadedContent(profile)
            }
        }
    }

    private func loadedContent(_ profile: UserProfile) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: JTSpacing.l) {
                Text("Profil")
                    .font(JTTypography.largeTitle)
                    .foregroundStyle(JTColors.textPrimary)

                header(profile)
                infoSection(profile)

                JTPrimaryButton(title: viewModel.isSigningOut ? "Déconnexion…" : "Se déconnecter") {
                    Task { await viewModel.signOut() }
                }
                .disabled(viewModel.isSigningOut)
            }
            .padding(JTSpacing.m)
        }
    }

    private func header(_ profile: UserProfile) -> some View {
        JTGlassCard {
            HStack(spacing: JTSpacing.m) {
                ZStack {
                    Circle().fill(JTColors.accentCyan)
                    Text(initials(for: profile.fullName))
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(Color.white)
                }
                .frame(width: 56, height: 56)

                VStack(alignment: .leading, spacing: 2) {
                    Text(profile.fullName.isEmpty ? "Sans nom" : profile.fullName)
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.textPrimary)
                    Text(profile.email)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                }
                Spacer()
            }
        }
    }

    private func infoSection(_ profile: UserProfile) -> some View {
        JTGlassCard {
            VStack(alignment: .leading, spacing: JTSpacing.s) {
                if let title = profile.title, !title.isEmpty {
                    infoRow(iconName: "briefcase", text: title)
                }
                if let location = profile.location, !location.isEmpty {
                    infoRow(iconName: "mappin.and.ellipse", text: location)
                }
                if let phone = profile.phone, !phone.isEmpty {
                    infoRow(iconName: "phone", text: phone)
                }
                infoRow(
                    iconName: "bell",
                    text: profile.remindersEnabled ? "Rappels de relance activés" : "Rappels de relance désactivés"
                )
            }
        }
    }

    private func infoRow(iconName: String, text: String) -> some View {
        Label(text, systemImage: iconName)
            .font(JTTypography.body)
            .foregroundStyle(JTColors.textPrimary)
    }

    private func initials(for fullName: String) -> String {
        let words = fullName.split(separator: " ").prefix(2)
        let letters = words.compactMap(\.first).map(String.init).joined().uppercased()
        return letters.isEmpty ? "?" : letters
    }
}

#Preview {
    ProfileView()
}
