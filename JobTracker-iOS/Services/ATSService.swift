import Foundation
import PDFKit
import Supabase

@MainActor
final class ATSService {
    static let shared = ATSService()

    private init() {}

    private var table: PostgrestQueryBuilder {
        SupabaseManager.shared.client.from("ats_analyses")
    }

    private struct AIPayload: Encodable {
        let systemPrompt: String
        let userContent: String
        let maxTokens: Int
        let json: Bool
    }

    private struct AIAnalysisResult: Decodable {
        let score: Int
        let missingKeywords: [String]
        let recommendations: String
    }

    private struct NewAnalysis: Encodable {
        let id: UUID
        let user_id: UUID
        let cv_id: UUID
        let title: String
        let job_description: String?
        let score: Int
        let missing_keywords: [String]
        let recommendations: String
    }

    /// Mirrors the web app's ATS_ANALYSIS_SYSTEM_PROMPT (src/lib/ai.ts) so both clients get
    /// consistent scoring from the shared "ai-assistant" edge function.
    private static let systemPrompt = """
    Tu es un expert en optimisation de CV pour les systèmes ATS (Applicant Tracking System).
    Analyse le CV fourni (et la description de poste si elle est donnée) et évalue sa compatibilité ATS.
    Réponds UNIQUEMENT avec un JSON valide, sans markdown, au format :
    {
      "score": number (0 à 100, compatibilité ATS globale),
      "missingKeywords": ["string"] (mots-clés importants absents du CV, déduits de la description de poste si fournie, sinon des standards du métier détecté),
      "recommendations": "string (2 à 4 phrases de recommandations concrètes pour améliorer le score)"
    }
    Contraintes : n'invente pas de mots-clés non pertinents, base-toi uniquement sur le contenu fourni.
    """

    func fetchAll() async throws -> [ATSAnalysis] {
        guard let userId = await SessionManager.shared.userId else { throw ServiceError.notAuthenticated }
        return try await table
            .select()
            .eq("user_id", value: userId)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func analyze(cvId: UUID, title: String, jobDescription: String? = nil) async throws -> ATSAnalysis {
        guard let userId = await SessionManager.shared.userId else { throw ServiceError.notAuthenticated }

        let cv: CVDocument = try await SupabaseManager.shared.client
            .from("cv_documents")
            .select()
            .eq("id", value: cvId)
            .single()
            .execute()
            .value

        // DOCX text extraction has no native iOS API (unlike PDF via PDFKit) — out of scope here.
        guard cv.fileType == .pdf else { throw ServiceError.notImplemented }

        let fileData = try await SupabaseManager.shared.client.storage
            .from("cv-documents")
            .download(path: cv.filePath)

        guard let document = PDFDocument(data: fileData) else { throw ServiceError.notImplemented }
        let cvText = (0..<document.pageCount)
            .compactMap { document.page(at: $0)?.string }
            .joined(separator: "\n")

        var userContent = "CV :\n\(cvText.prefix(12000))"
        if let jobDescription, !jobDescription.isEmpty {
            userContent += "\n\nDescription du poste :\n\(jobDescription.prefix(4000))"
        }

        let result: AIAnalysisResult = try await SupabaseManager.shared.client.functions.invoke(
            "ai-assistant",
            options: FunctionInvokeOptions(
                body: AIPayload(
                    systemPrompt: Self.systemPrompt,
                    userContent: userContent,
                    maxTokens: 1200,
                    json: true
                )
            )
        )

        let newAnalysis = NewAnalysis(
            id: UUID(),
            user_id: userId,
            cv_id: cvId,
            title: title,
            job_description: jobDescription,
            score: result.score,
            missing_keywords: result.missingKeywords,
            recommendations: result.recommendations
        )

        return try await table
            .insert(newAnalysis)
            .select()
            .single()
            .execute()
            .value
    }
}
