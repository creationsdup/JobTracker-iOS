import SwiftUI
import PDFKit
import QuickLook

struct CVPreviewView: View {
    let cv: CVDocument

    @State private var localURL: URL?
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if let errorMessage {
                    JTEmptyState(
                        iconName: "exclamationmark.triangle",
                        title: "Aperçu indisponible",
                        message: errorMessage
                    )
                    .padding()
                } else if let localURL {
                    switch cv.fileType {
                    case .pdf:
                        PDFKitView(url: localURL)
                            .ignoresSafeArea(edges: .bottom)
                    case .docx:
                        QuickLookView(url: localURL)
                            .ignoresSafeArea(edges: .bottom)
                    }
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle(cv.fileName)
            .navigationBarTitleDisplayMode(.inline)
            .task { await download() }
        }
    }

    private func download() async {
        guard localURL == nil else { return }
        do {
            let signed = try await CVService.shared.signedURL(for: cv)
            let (data, _) = try await URLSession.shared.data(from: signed)
            let temp = FileManager.default.temporaryDirectory.appendingPathComponent(cv.fileName)
            try data.write(to: temp, options: .atomic)
            localURL = temp
        } catch {
            errorMessage = UserFacingError.message(for: error)
        }
    }
}

private struct PDFKitView: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.document = PDFDocument(url: url)
        return view
    }
    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document == nil { uiView.document = PDFDocument(url: url) }
    }
}

private struct QuickLookView: UIViewControllerRepresentable {
    let url: URL

    func makeCoordinator() -> Coordinator { Coordinator(url: url) }

    func makeUIViewController(context: Context) -> QLPreviewController {
        let controller = QLPreviewController()
        controller.dataSource = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: QLPreviewController, context: Context) {
        context.coordinator.url = url
        controller.reloadData()
    }

    final class Coordinator: NSObject, QLPreviewControllerDataSource {
        var url: URL
        init(url: URL) { self.url = url }
        func numberOfPreviewItems(in controller: QLPreviewController) -> Int { 1 }
        func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
            url as NSURL
        }
    }
}
