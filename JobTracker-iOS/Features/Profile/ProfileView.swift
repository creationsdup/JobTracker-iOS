import SwiftUI

struct ProfileView: View {
    @State private var viewModel = ProfileViewModel()
    @State private var isConfirmingDelete = false
    @AppStorage(JTPreferenceKey.showApplicationStatusBar) private var showStatusBar = false

    var body: some View {
        NavigationStack {
            content
                .background(JTAppBackground())
                .navigationBarTitleDisplayMode(.inline)
                .task { await viewModel.load() }
                .refreshable { await viewModel.load(force: true) }
                .animation(.snappy(duration: 0.25), value: viewModel.state)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .tint(JTColors.accentCyanDark)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .error(let message):
            JTEmptyState(
                iconName: "exclamationmark.triangle",
                title: "Impossible de charger le profil",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await viewModel.load(force: true) } }
            )
            .padding(JTSpacing.m)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded:
            if let profile = viewModel.profile {
                loadedContent(profile)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
    }

    private func loadedContent(_ profile: UserProfile) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: JTLayout.sectionSpacing) {
                title
                header(profile)
                statsSection
                infoSection(profile)
                settingsSection

                JTPrimaryButton(title: viewModel.isSigningOut ? "Déconnexion…" : "Se déconnecter") {
                    Task { await viewModel.signOut() }
                }
                .disabled(viewModel.isSigningOut)
                .opacity(viewModel.isSigningOut ? 0.65 : 1)

                deleteAccountSection
            }
            .padding(.horizontal, JTLayout.screenHorizontalPadding)
            .padding(.top, JTLayout.screenTopPadding)
            .padding(.bottom, JTLayout.contentBottomClearance)
        }
    }

    private var title: some View {
        JTPageHeader(title: "Profil", subtitle: "Statistiques et préférences")
    }

    private func header(_ profile: UserProfile) -> some View {
        JTGlassCard {
            HStack(spacing: JTSpacing.m) {
                ZStack {
                    Circle().fill(JTColors.primaryGradient)
                    Text(initials(for: profile.fullName))
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color.white)
                }
                .frame(width: 60, height: 60)

                VStack(alignment: .leading, spacing: 3) {
                    Text(profile.fullName.isEmpty ? "Sans nom" : profile.fullName)
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.textPrimary)
                    Text(profile.email)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                    if let title = profile.title, !title.isEmpty {
                        Text(title)
                            .font(JTTypography.caption)
                            .foregroundStyle(JTColors.textSecondary)
                    }
                }
                Spacer()
            }
        }
    }

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Statistiques")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: JTSpacing.m) {
                JTStatTile(title: "Total", value: "\(viewModel.totalApplications)", iconName: "folder.fill", tint: JTColors.sky.opacity(0.35))
                JTStatTile(title: "En cours", value: "\(viewModel.activeApplications)", iconName: "clock.fill", tint: JTColors.statusTint(.applied))
                JTStatTile(title: "Entretiens", value: "\(viewModel.interviewCount)", iconName: "person.2.fill", tint: JTColors.statusTint(.interview))
                JTStatTile(title: "Offres", value: "\(viewModel.offerCount)", iconName: "sparkles", tint: JTColors.statusTint(.offer))
            }

            statusDonutCard

            JTGlassCard {
                VStack(alignment: .leading, spacing: JTSpacing.m) {
                    HStack {
                        Text("Taux de réponse")
                            .font(JTTypography.cardTitle)
                            .foregroundStyle(JTColors.textPrimary)
                        Spacer()
                        Text("\(viewModel.responseRate)%")
                            .font(JTTypography.cardTitle)
                            .foregroundStyle(JTColors.accentCyanDark)
                    }
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule().fill(JTColors.sky.opacity(0.35))
                            Capsule()
                                .fill(JTColors.responseGradient)
                                .frame(width: proxy.size.width * min(Double(viewModel.responseRate) / 100, 1))
                        }
                    }
                    .frame(height: 12)
                }
            }
        }
    }

    private var statusSegments: [JTDonutSegment] {
        let counts = Dictionary(uniqueKeysWithValues: viewModel.pipelineCounts.map { ($0.status, $0.count) })
        return [
            JTDonutSegment(label: "En cours", value: counts[.applied] ?? 0, color: JTColors.teal),
            JTDonutSegment(label: "Entretiens", value: counts[.interview] ?? 0, color: JTColors.amber),
            JTDonutSegment(label: "Offres", value: counts[.offer] ?? 0, color: JTColors.success),
            JTDonutSegment(label: "Refusées", value: counts[.rejected] ?? 0, color: JTColors.danger)
        ]
    }

    private var statusDonutCard: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            Text("Répartition des statuts")
                .font(JTTypography.cardTitle)
                .foregroundStyle(JTColors.textPrimary)
            JTGlassCard {
                JTDonutChart(segments: statusSegments)
            }
        }
    }

    private func infoSection(_ profile: UserProfile) -> some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Informations")
            JTGlassCard {
                VStack(alignment: .leading, spacing: JTSpacing.m) {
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
    }

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            JTSectionHeader(title: "Paramètres")
            JTGlassCard {
                VStack(spacing: JTSpacing.m) {
                    Toggle(isOn: $showStatusBar) {
                        Label("Barre de statut sur les candidatures", systemImage: "rectangle.lefthalf.inset.filled")
                            .font(JTTypography.body)
                            .foregroundStyle(JTColors.textPrimary)
                    }
                    .tint(JTColors.accentCyan)

                    settingsRow("Notifications", iconName: "bell.fill")
                    settingsRow("Export CSV", iconName: "square.and.arrow.down.fill")
                    settingsRow("Apparence", iconName: "paintpalette.fill")
                    settingsRow("Données", iconName: "externaldrive.fill")
                }
            }
        }
    }

    private var deleteAccountSection: some View {
        VStack(spacing: JTSpacing.xs) {
            Button(role: .destructive) {
                isConfirmingDelete = true
            } label: {
                Text(viewModel.isDeletingAccount ? "Suppression…" : "Supprimer mon compte")
                    .font(JTTypography.body.weight(.semibold))
                    .foregroundStyle(JTColors.danger)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .disabled(viewModel.isDeletingAccount)
            .accessibilityLabel("Supprimer mon compte")
            .accessibilityHint("Supprime définitivement le compte et toutes les données")

            if let message = viewModel.deleteErrorMessage {
                Text(message)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.danger)
                    .multilineTextAlignment(.center)
            }
        }
        .confirmationDialog(
            "Supprimer définitivement votre compte ?",
            isPresented: $isConfirmingDelete,
            titleVisibility: .visible
        ) {
            Button("Supprimer mon compte", role: .destructive) {
                Task { await viewModel.deleteAccount() }
            }
            Button("Annuler", role: .cancel) {}
        } message: {
            Text("Cette action est irréversible. Vos candidatures, documents et données de profil seront effacés.")
        }
    }

    private func infoRow(iconName: String, text: String) -> some View {
        Label(text, systemImage: iconName)
            .font(JTTypography.body)
            .foregroundStyle(JTColors.textPrimary)
    }

    /// Not wired to a destination yet — intentionally has no chevron or button styling
    /// so it doesn't look tappable (see UX audit: rows styled like navigation with no
    /// actual destination create a false affordance).
    private func settingsRow(_ title: String, iconName: String) -> some View {
        HStack {
            Label(title, systemImage: iconName)
                .font(JTTypography.body)
                .foregroundStyle(JTColors.textPrimary)
            Spacer()
            Text("Bientôt")
                .font(JTTypography.caption)
                .foregroundStyle(JTColors.textSecondary)
        }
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
