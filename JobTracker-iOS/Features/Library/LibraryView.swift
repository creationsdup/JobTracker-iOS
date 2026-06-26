import SwiftUI

struct LibraryView: View {
    enum Segment: String, CaseIterable, Identifiable {
        case cv = "CV"
        case elements = "Éléments"
        var id: String { rawValue }
    }

    @State private var segment: Segment = .cv
    @State private var cvViewModel = CVListViewModel()
    @State private var elementsViewModel = LibraryViewModel()

    var body: some View {
        NavigationStack {
            content
                .background(JTAppBackground())
                .navigationBarTitleDisplayMode(.inline)
                .task {
                    await cvViewModel.load()
                    await elementsViewModel.load()
                }
                .refreshable {
                    await cvViewModel.load(force: true)
                    await elementsViewModel.load(force: true)
                }
                .animation(.snappy(duration: 0.25), value: segment)
                .animation(.snappy(duration: 0.25), value: cvViewModel.state)
                .animation(.snappy(duration: 0.25), value: elementsViewModel.state)
        }
    }

    @ViewBuilder
    private var content: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: JTLayout.sectionSpacing) {
                JTPageHeader(title: "Bibliothèque")

                Picker("Segment", selection: $segment) {
                    ForEach(Segment.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)

                JTSearchBar(text: searchBinding, prompt: searchPrompt)

                switch segment {
                case .cv:
                    cvContent
                case .elements:
                    elementsContent
                }
            }
            .padding(.horizontal, JTLayout.screenHorizontalPadding)
            .padding(.top, JTLayout.screenTopPadding)
            .padding(.bottom, JTLayout.contentBottomClearance)
        }
        .scrollIndicators(.hidden)
    }

    @ViewBuilder
    private var cvContent: some View {
        switch cvViewModel.state {
        case .loading:
            ProgressView().frame(maxWidth: .infinity).padding(.top, JTSpacing.xl)
        case .error(let message):
            JTEmptyState(
                iconName: "exclamationmark.triangle",
                title: "Impossible de charger les CV",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await cvViewModel.load(force: true) } }
            )
        case .loaded:
            CVSectionView(viewModel: cvViewModel)
        }
    }

    @ViewBuilder
    private var elementsContent: some View {
        switch elementsViewModel.state {
        case .loading:
            ProgressView().frame(maxWidth: .infinity).padding(.top, JTSpacing.xl)
        case .error(let message):
            JTEmptyState(
                iconName: "exclamationmark.triangle",
                title: "Impossible de charger la bibliothèque",
                message: message,
                actionTitle: "Réessayer",
                action: { Task { await elementsViewModel.load(force: true) } }
            )
        case .loaded:
            ElementsSectionView(
                viewModel: elementsViewModel,
                cvNames: Dictionary(uniqueKeysWithValues: cvViewModel.documents.map { ($0.id, $0.fileName) })
            )
        }
    }

    private var searchBinding: Binding<String> {
        switch segment {
        case .cv:
            return Binding(get: { cvViewModel.searchText }, set: { cvViewModel.searchText = $0 })
        case .elements:
            return Binding(get: { elementsViewModel.searchText }, set: { elementsViewModel.searchText = $0 })
        }
    }

    private var searchPrompt: String {
        segment == .cv ? "Rechercher un CV" : "Rechercher une expérience, une formation"
    }
}

#Preview {
    LibraryView()
}
