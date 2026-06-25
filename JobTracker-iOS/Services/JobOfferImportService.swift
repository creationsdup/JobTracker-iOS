import Foundation
import Supabase

struct JobOfferAnalysis: Decodable {
    let company: String
    let position: String
    let location: String?
    let contractType: String?
    let notes: String?
    let companyWebsite: String?
}

@MainActor
final class JobOfferImportService {
    static let shared = JobOfferImportService()

    private init() {}

    private struct AIPayload: Encodable {
        let systemPrompt: String
        let userContent: String
        let maxTokens: Int
        let json: Bool
        let url: String
    }

    /// Ported verbatim from the web app's JobOfferImporter.tsx (lines 25-39) so both
    /// clients get the same extraction behavior from the shared "ai-assistant" edge function.
    private static let systemPrompt = """
    Tu es un assistant qui analyse des offres d'emploi.
    Le texte fourni est soit le contenu extrait d'une page d'offre d'emploi, soit (si l'extraction a échoué) une simple URL — dans ce dernier cas, infère les informations les plus probables à partir de l'URL.
    Le texte peut aussi contenir une liste de "Domaines liés trouvés sur la page" : si présente, identifie lequel correspond le plus probablement au site officiel de l'entreprise (pas un réseau social, pas un outil de candidature tiers type Workday/Greenhouse/Lever sauf s'il n'y a pas d'autre option).
    Extrait les informations clés de l'offre fournie.
    Réponds UNIQUEMENT avec un JSON valide, sans markdown ni texte autour.
    Format attendu :
    {
      "company": "string",
      "position": "string",
      "location": "string | null",
      "contractType": "CDI" | "CDD" | "STAGE" | "ALTERNANCE" | null,
      "notes": "string (résumé court de 2-3 phrases de l'offre)",
      "companyWebsite": "string | null (domaine du site officiel de l'entreprise, ex: \\"decathlon.com\\", ou null si non identifiable)"
    }
    Pour "contractType", utilise UNIQUEMENT une de ces 4 valeurs exactes, ou null si le type de contrat n'est pas mentionné dans l'offre. N'invente jamais d'autre valeur.
    """

    func analyze(url: String) async throws -> JobOfferAnalysis {
        try await SupabaseManager.shared.client.functions.invoke(
            "ai-assistant",
            options: FunctionInvokeOptions(
                body: AIPayload(
                    systemPrompt: Self.systemPrompt,
                    userContent: url,
                    maxTokens: 1400,
                    json: true,
                    url: url
                )
            )
        )
    }
}
