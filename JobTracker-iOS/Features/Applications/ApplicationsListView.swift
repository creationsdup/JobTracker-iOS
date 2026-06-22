import SwiftUI

struct ApplicationsListView: View {
    @State private var viewModel = ApplicationsViewModel()
    @State private var pendingDelete: JobApplication?

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    var body: some View {
        NavigationStack {
            content
                .background(JTColors.appBackground)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar(.hidden, for: .tabBar)
                .onAppear { Task { await viewModel.load() } }
                .refreshable { await viewModel.load() }
                .navigationDestination(for: JobApplication.self) { application in
                    ApplicationDetailView(application: application)
                }
                .alert(
                    "Supprimer cette candidature ?",
                    isPresented: Binding(
                        get: { pendingDelete != nil },
                        set: { isPresented in if !isPresented { pendingDelete = nil } }
                    ),
                    presenting: pendingDelete
                ) { application in
                    Button("Supprimer", role: .destructive) {
                        Task { await viewModel.delete(application) }
                    }
                    Button("Annuler", role: .cancel) {}
                } message: { application in
                    Text("\(application.companyName) — \(application.jobTitle)")
                }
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
                title: "Impossible de charger les candidatures",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await viewModel.load() } }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded:
            loadedContent
        }
    }

    @ViewBuilder
    private var loadedContent: some View {
        List {
            Text("Candidatures")
                .font(JTTypography.largeTitle)
                .foregroundStyle(JTColors.textPrimary)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: JTSpacing.m, leading: JTSpacing.m, bottom: 0, trailing: JTSpacing.m))

            JTSearchBar(text: $viewModel.searchText, prompt: "Rechercher une entreprise, un poste")
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: JTSpacing.s, leading: JTSpacing.m, bottom: 0, trailing: JTSpacing.m))

            filterChips
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: JTSpacing.s, leading: JTSpacing.m, bottom: 0, trailing: JTSpacing.m))

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.danger)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: JTSpacing.xs, leading: JTSpacing.m, bottom: 0, trailing: JTSpacing.m))
            }

            if viewModel.filteredApplications.isEmpty {
                JTEmptyState(
                    iconName: "tray",
                    title: "Aucune candidature pour le moment",
                    message: "Ajoutez votre première candidature pour commencer votre suivi."
                )
                .frame(maxWidth: .infinity)
                .padding(.top, JTSpacing.xl)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            } else {
                ForEach(viewModel.filteredApplications) { application in
                    NavigationLink(value: application) {
                        JTApplicationCard(application: application, dateFormatter: Self.dateFormatter)
                    }
                    .buttonStyle(.plain)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: JTSpacing.xs, leading: JTSpacing.m, bottom: JTSpacing.xs, trailing: JTSpacing.m))
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            pendingDelete = application
                        } label: {
                            Label("Supprimer", systemImage: "trash")
                        }
                        Button {
                            Task { await viewModel.reject(application) }
                        } label: {
                            Label("Refuser", systemImage: "xmark.circle")
                        }
                        .tint(JTColors.danger)
                    }
                    .swipeActions(edge: .leading) {
                        NavigationLink(value: application) {
                            Label("Modifier", systemImage: "pencil")
                        }
                        .tint(JTColors.accentCyan)
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: JTSpacing.tabBarClearance)
        }
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: JTSpacing.s) {
                JTFilterChip(title: "Tout", isSelected: viewModel.selectedFilter == nil) {
                    viewModel.selectedFilter = nil
                }
                ForEach(ApplicationStatus.allCases) { status in
                    JTFilterChip(title: status.displayName, isSelected: viewModel.selectedFilter == status) {
                        viewModel.selectedFilter = status
                    }
                }
            }
        }
    }
}

#Preview {
    ApplicationsListView()
}
