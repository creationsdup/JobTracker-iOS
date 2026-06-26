import SwiftUI
import UniformTypeIdentifiers

struct CVSectionView: View {
    @Bindable var viewModel: CVListViewModel

    @State private var showImporter = false
    @State private var activeSheet: ActiveSheet?
    @State private var pendingDelete: CVDocument?

    private enum ActiveSheet: Identifiable {
        case preview(CVDocument)
        case share(URL)
        var id: String {
            switch self {
            case .preview(let cv): "preview-\(cv.id)"
            case .share(let url): "share-\(url.absoluteString)"
            }
        }
    }

    private static let docxType = UTType(filenameExtension: "docx") ?? .data

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy"
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: JTSpacing.m) {
            JTPrimaryButton(title: "Importer un CV") { showImporter = true }

            if viewModel.filtered.isEmpty {
                JTEmptyState(
                    iconName: "doc.badge.plus",
                    title: "Aucun CV",
                    message: "Importe ton premier CV (PDF ou DOCX) pour le retrouver ici.",
                    actionTitle: "Importer",
                    action: { showImporter = true }
                )
                .frame(maxWidth: .infinity)
            } else {
                ForEach(viewModel.filtered) { cv in
                    CVCard(cv: cv, dateFormatter: Self.dateFormatter)
                        .contentShape(Rectangle())
                        .onTapGesture { activeSheet = .preview(cv) }
                        .contextMenu { menu(for: cv) }
                }
            }
        }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [.pdf, Self.docxType],
            allowsMultipleSelection: false
        ) { result in
            if case let .success(urls) = result, let url = urls.first {
                Task { await viewModel.importCV(from: url) }
            }
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .preview(let cv): CVPreviewView(cv: cv)
            case .share(let url): ShareSheet(url: url)
            }
        }
        .confirmationDialog(
            "Supprimer ce CV ?",
            isPresented: deleteDialogBinding,
            titleVisibility: .visible
        ) {
            Button("Supprimer", role: .destructive) {
                if let cv = pendingDelete { Task { await viewModel.delete(cv) } }
            }
            Button("Annuler", role: .cancel) {}
        }
        .alert("Action impossible", isPresented: actionErrorBinding) {
            Button("OK", role: .cancel) { viewModel.actionError = nil }
        } message: {
            Text(viewModel.actionError ?? "")
        }
    }

    @ViewBuilder
    private func menu(for cv: CVDocument) -> some View {
        Button { activeSheet = .preview(cv) } label: { Label("Prévisualiser", systemImage: "eye") }
        Button { Task { await share(cv) } } label: { Label("Partager", systemImage: "square.and.arrow.up") }
        Menu {
            ForEach(CVStatus.allCases) { status in
                Button(status.displayName) { Task { await viewModel.setStatus(cv, to: status) } }
            }
        } label: { Label("Changer le statut", systemImage: "tag") }
        Button(role: .destructive) { pendingDelete = cv } label: { Label("Supprimer", systemImage: "trash") }
    }

    private func share(_ cv: CVDocument) async {
        do {
            let signed = try await CVService.shared.signedURL(for: cv)
            let (data, _) = try await URLSession.shared.data(from: signed)
            let temp = FileManager.default.temporaryDirectory.appendingPathComponent(cv.fileName)
            try data.write(to: temp, options: .atomic)
            activeSheet = .share(temp)
        } catch {
            viewModel.actionError = UserFacingError.message(for: error)
        }
    }

    // MARK: - Bindings

    private var deleteDialogBinding: Binding<Bool> {
        Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } })
    }

    private var actionErrorBinding: Binding<Bool> {
        Binding(get: { viewModel.actionError != nil }, set: { if !$0 { viewModel.actionError = nil } })
    }

}

private struct CVCard: View {
    let cv: CVDocument
    let dateFormatter: DateFormatter

    var body: some View {
        JTGlassCard {
            HStack(spacing: JTSpacing.m) {
                Image(systemName: cv.typeIconName)
                    .font(.title2)
                    .foregroundStyle(JTColors.accentCyanDark)
                    .frame(width: 40)

                VStack(alignment: .leading, spacing: 4) {
                    Text(cv.fileName)
                        .font(JTTypography.cardTitle)
                        .foregroundStyle(JTColors.textPrimary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Text("\(cv.formattedSize) · \(dateFormatter.string(from: cv.createdAt))")
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                    HStack(spacing: JTSpacing.s) {
                        Text(cv.status.displayName)
                            .font(JTTypography.caption.weight(.semibold))
                            .foregroundStyle(cv.status.textColor)
                            .padding(.horizontal, JTSpacing.s)
                            .padding(.vertical, 4)
                            .background(cv.status.tint, in: Capsule())
                        if let score = cv.atsScore, let tone = cv.scoreTone {
                            Text("ATS \(score)")
                                .font(JTTypography.caption.weight(.semibold))
                                .foregroundStyle(tone.color)
                                .padding(.horizontal, JTSpacing.s)
                                .padding(.vertical, 4)
                                .background(tone.color.opacity(0.16), in: Capsule())
                        }
                    }
                }
                Spacer(minLength: 0)
            }
        }
    }
}

private struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
