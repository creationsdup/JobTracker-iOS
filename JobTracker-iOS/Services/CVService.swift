import Foundation
import Supabase

@MainActor
final class CVService {
    static let shared = CVService()

    private init() {}

    private static let bucket = "cv-documents"

    private var table: PostgrestQueryBuilder {
        SupabaseManager.shared.client.from("cv_documents")
    }

    private var storage: StorageFileApi {
        SupabaseManager.shared.client.storage.from(Self.bucket)
    }

    func fetchAll() async throws -> [CVDocument] {
        guard let userId = await SessionManager.shared.userId else { throw ServiceError.notAuthenticated }
        return try await table
            .select()
            .eq("user_id", value: userId)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    nonisolated static func storagePath(userId: UUID, cvId: UUID, fileName: String) -> String {
        "\(userId.uuidString.lowercased())/\(cvId.uuidString.lowercased())/\(fileName)"
    }

    func upload(fileURL: URL) async throws -> CVDocument {
        guard let userId = await SessionManager.shared.userId else { throw ServiceError.notAuthenticated }

        let fileName = fileURL.lastPathComponent
        let scoped = fileURL.startAccessingSecurityScopedResource()
        defer { if scoped { fileURL.stopAccessingSecurityScopedResource() } }

        let data = try Data(contentsOf: fileURL)
        if let validationError = CVImport.validate(fileName: fileName, fileSize: data.count) {
            throw validationError
        }

        let cvId = UUID()
        let fileType = CVImport.fileType(for: fileName)
        let path = Self.storagePath(userId: userId, cvId: cvId, fileName: fileName)
        let contentType = fileType == .pdf
            ? "application/pdf"
            : "application/vnd.openxmlformats-officedocument.wordprocessingml.document"

        try await storage.upload(path, data: data, options: FileOptions(contentType: contentType))

        struct NewCV: Encodable {
            let id: UUID
            let user_id: UUID
            let file_name: String
            let file_path: String
            let file_type: String
            let file_size: Int
            let status: String
        }

        do {
            return try await table
                .insert(NewCV(
                    id: cvId,
                    user_id: userId,
                    file_name: fileName,
                    file_path: path,
                    file_type: fileType.rawValue,
                    file_size: data.count,
                    status: CVStatus.toReview.rawValue
                ))
                .select()
                .single()
                .execute()
                .value
        } catch {
            try? await storage.remove(paths: [path])
            throw error
        }
    }

    func delete(_ cv: CVDocument) async throws {
        try await table.delete().eq("id", value: cv.id).execute()
        // Best-effort : le fichier peut déjà être absent, ne pas bloquer la suppression de la fiche.
        try? await storage.remove(paths: [cv.filePath])
    }

    func updateStatus(_ cv: CVDocument, to status: CVStatus) async throws -> CVDocument {
        struct StatusUpdate: Encodable {
            let status: String
            let updated_at: String
        }
        let now = ISO8601DateFormatter().string(from: Date())
        return try await table
            .update(StatusUpdate(status: status.rawValue, updated_at: now))
            .eq("id", value: cv.id)
            .select()
            .single()
            .execute()
            .value
    }

    func signedURL(for cv: CVDocument) async throws -> URL {
        try await storage.createSignedURL(path: cv.filePath, expiresIn: 300)
    }
}
