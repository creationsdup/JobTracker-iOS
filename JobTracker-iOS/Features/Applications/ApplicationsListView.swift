import SwiftUI

struct ApplicationsListView: View {
    @State private var viewModel = ApplicationsViewModel()
    @State private var pendingDelete: JobApplication?
    @State private var editingApplication: JobApplication?
    @State private var isShowingNewApplication = false
    @State private var selectedApplication: JobApplication?

    var body: some View {
        NavigationStack {
            content
                .background(JTAppBackground())
                .navigationBarTitleDisplayMode(.inline)
                .onAppear { Task { await viewModel.load() } }
                .refreshable { await viewModel.load(force: true) }
                .animation(.snappy(duration: 0.25), value: viewModel.state)
                .animation(.snappy(duration: 0.2), value: viewModel.selectedFilter)
                .animation(.snappy(duration: 0.2), value: viewModel.searchText)
                .animation(.snappy(duration: 0.22), value: viewModel.applications)
                .navigationDestination(item: $selectedApplication) { application in
                    ApplicationDetailView(application: application) { updatedApplication in
                        selectedApplication = updatedApplication
                        viewModel.applyLocalUpdate(updatedApplication)
                    }
                }
                .fullScreenCover(isPresented: $isShowingNewApplication) {
                    NewApplicationView { _ in
                        Task { await viewModel.load(force: true) }
                    }
                }
                .fullScreenCover(item: $editingApplication) { application in
                    NewApplicationView(application: application) { _ in
                        Task { await viewModel.load(force: true) }
                    }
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
                    Text("\(application.companyName) - \(application.jobTitle)")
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
                action: { Task { await viewModel.load(force: true) } }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded:
            loadedContent
                .transition(.opacity.combined(with: .move(edge: .bottom)))
        }
    }

    private var loadedContent: some View {
        List {
            HStack(alignment: .top) {
                JTPageHeader(title: "Mes candidatures")

                Spacer()

                Button {
                    isShowingNewApplication = true
                } label: {
                    Image(systemName: "plus")
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(JTColors.textPrimary)
                        .frame(width: 44, height: 44)
                        .background(JTColors.sky.opacity(0.14), in: Circle())
                        .overlay(Circle().strokeBorder(JTColors.borderSoft, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Ajouter une candidature")
            }
                .frame(maxWidth: .infinity, alignment: .leading)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: JTLayout.screenTopPadding, leading: JTSpacing.m, bottom: JTSpacing.m, trailing: JTSpacing.m))

            Section {
                searchRow
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 0, leading: JTSpacing.m, bottom: JTSpacing.xs, trailing: JTSpacing.m))

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(JTTypography.caption)
                    .foregroundStyle(JTColors.danger)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }

            Text(listHeaderTitle)
                .font(JTTypography.caption.weight(.semibold))
                .foregroundStyle(JTColors.textSecondary)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 0, leading: JTSpacing.m, bottom: JTSpacing.xs, trailing: JTSpacing.m))

            if viewModel.filteredApplications.isEmpty {
                JTEmptyState(
                    iconName: "tray",
                    title: "Aucune candidature",
                    message: "Ajoutez une candidature ou modifiez vos filtres."
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, JTSpacing.xl)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            } else {
                ForEach(viewModel.filteredApplications) { application in
                        Button {
                            selectedApplication = application
                        } label: {
                            JTApplicationCard(
                                application: application,
                                isFavorite: viewModel.isFavorite(application)
                            )
                        }
                        .buttonStyle(.plain)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: JTSpacing.xs, leading: JTSpacing.m, bottom: JTSpacing.xs, trailing: JTSpacing.m))
                        .contextMenu {
                            Button {
                                editingApplication = application
                            } label: {
                                Label("Modifier", systemImage: "pencil")
                            }

                            if application.status != .rejected {
                                Button(role: .destructive) {
                                    Task { await viewModel.reject(application) }
                                } label: {
                                    Label("Marquer refusée", systemImage: "xmark.circle")
                                }
                            }
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                pendingDelete = application
                            } label: {
                                Label("Supprimer", systemImage: "trash")
                            }

                            if application.status != .rejected {
                                Button {
                                    Task { await viewModel.reject(application) }
                                } label: {
                                    Label("Refuser", systemImage: "xmark.circle")
                                }
                                .tint(JTColors.danger)
                            }
                        }
                        .swipeActions(edge: .leading) {
                            Button {
                                editingApplication = application
                            } label: {
                                Label("Modifier", systemImage: "pencil")
                            }
                            .tint(JTColors.accentCyan)

                            Button {
                                viewModel.toggleFavorite(application)
                            } label: {
                                if viewModel.isFavorite(application) {
                                    Label("Retirer des favoris", systemImage: "star.slash")
                                } else {
                                    Label("Marquer favori", systemImage: "star")
                                }
                            }
                            .tint(JTColors.warning)
                        }
                    }
                }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .scrollIndicators(.hidden)
        .contentMargins(.top, 0, for: .scrollContent)
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: JTSpacing.l)
        }
    }

    private var searchRow: some View {
        HStack(spacing: JTSpacing.s) {
            JTSearchBar(text: $viewModel.searchText, prompt: "Rechercher une entreprise, un poste")
            filterMenu
            sortMenu
        }
    }

    private var filterMenu: some View {
        Menu {
            Button {
                viewModel.selectedFilter = nil
            } label: {
                if viewModel.selectedFilter == nil {
                    Label("Tout", systemImage: "checkmark")
                } else {
                    Text("Tout")
                }
            }
            ForEach(ApplicationStatus.allCases) { status in
                Button {
                    viewModel.selectedFilter = status
                } label: {
                    if viewModel.selectedFilter == status {
                        Label(status.displayName, systemImage: "checkmark")
                    } else {
                        Text(status.displayName)
                    }
                }
            }
        } label: {
            Image(systemName: viewModel.selectedFilter == nil ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
                .font(.callout.weight(.semibold))
                .foregroundStyle(JTColors.textPrimary)
                .frame(width: 48, height: 48)
                .background(JTColors.sky.opacity(0.14), in: Circle())
                .overlay(Circle().strokeBorder(JTColors.borderSoft, lineWidth: 1))
        }
        .accessibilityLabel("Filtrer les candidatures")
    }

    private var sortMenu: some View {
        Menu {
            ForEach(ApplicationsViewModel.SortOption.allCases) { option in
                Button {
                    viewModel.sortOption = option
                } label: {
                    if viewModel.sortOption == option {
                        Label(option.rawValue, systemImage: "checkmark")
                    } else {
                        Text(option.rawValue)
                    }
                }
            }
        } label: {
            Image(systemName: "slider.horizontal.3")
                .font(.callout.weight(.semibold))
                .foregroundStyle(JTColors.textPrimary)
                .frame(width: 48, height: 48)
                .background(JTColors.sky.opacity(0.14), in: Circle())
                .overlay(Circle().strokeBorder(JTColors.borderSoft, lineWidth: 1))
        }
        .accessibilityLabel("Trier les candidatures")
    }

    private var listHeaderTitle: String {
        if let selectedFilter = viewModel.selectedFilter {
            return selectedFilter.displayName
        }
        return "\(viewModel.totalCount) candidature\(viewModel.totalCount > 1 ? "s" : "")"
    }

}

#Preview {
    ApplicationsListView()
}
