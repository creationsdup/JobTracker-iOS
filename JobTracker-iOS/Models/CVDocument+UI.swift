import SwiftUI

enum CVScoreTone {
    case success, warning, danger

    init(score: Int) {
        if score >= 75 { self = .success }
        else if score >= 50 { self = .warning }
        else { self = .danger }
    }

    var color: Color {
        switch self {
        case .success: JTColors.success
        case .warning: JTColors.warning
        case .danger: JTColors.danger
        }
    }
}

extension CVDocument {
    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: Int64(fileSize), countStyle: .file)
    }

    var typeIconName: String {
        switch fileType {
        case .pdf: "doc.richtext"
        case .docx: "doc.text"
        }
    }

    var scoreTone: CVScoreTone? {
        atsScore.map(CVScoreTone.init(score:))
    }
}

extension CVStatus {
    var tint: Color {
        switch self {
        case .active: JTColors.success.opacity(0.16)
        case .toReview: JTColors.warning.opacity(0.18)
        case .archived: JTColors.borderSoft
        }
    }

    var textColor: Color {
        switch self {
        case .active: JTColors.success
        case .toReview: JTColors.warning
        case .archived: JTColors.textSecondary
        }
    }
}

enum CVImport {
    static let maxSizeBytes = 5_242_880  // 5 Mo

    enum ValidationError: Error, Equatable {
        case unsupportedFormat
        case tooLarge
    }

    static func validate(fileName: String, fileSize: Int) -> ValidationError? {
        let lower = fileName.lowercased()
        guard lower.hasSuffix(".pdf") || lower.hasSuffix(".docx") else { return .unsupportedFormat }
        guard fileSize <= maxSizeBytes else { return .tooLarge }
        return nil
    }

    static func fileType(for fileName: String) -> CVFileType {
        fileName.lowercased().hasSuffix(".pdf") ? .pdf : .docx
    }
}
