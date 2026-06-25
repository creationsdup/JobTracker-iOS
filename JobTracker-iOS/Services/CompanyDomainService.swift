import Foundation
import Supabase

/// Shared (not per-user) catalogue of company name -> website domain, used to derive
/// favicon-based logos for application cards. Mirrors the web app's company_domains table.
@MainActor
final class CompanyDomainService {
    static let shared = CompanyDomainService()

    private init() {}

    private struct Row: Decodable {
        let nameNormalized: String
        let domain: String

        enum CodingKeys: String, CodingKey {
            case nameNormalized = "name_normalized"
            case domain
        }
    }

    private var cache: [String: String]?

    /// "SNCF Voyageurs SAS" -> "sncf voyageurs", to match how rows are stored.
    static func normalize(_ name: String) -> String {
        let folded = name
            .lowercased()
            .folding(options: .diacriticInsensitive, locale: .current)
            .replacingOccurrences(of: "['’`]", with: "", options: .regularExpression)
            .replacingOccurrences(of: "[^a-z0-9\\s]", with: " ", options: .regularExpression)

        let suffixes = ["sas", "sasu", "sarl", "sa", "eurl", "sci", "inc", "llc", "ltd", "plc",
                         "gmbh", "ag", "nv", "bv", "srl", "spa", "corp", "corporation", "co",
                         "company", "group", "holding", "holdings"]
        let suffixPattern = "\\b(\(suffixes.joined(separator: "|")))\\b"
        let withoutSuffixes = folded.replacingOccurrences(of: suffixPattern, with: " ", options: .regularExpression)

        return withoutSuffixes
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespaces)
    }

    func domain(for companyName: String) async -> String? {
        let domains = await loadDomains()
        return domains[Self.normalize(companyName)]
    }

    private func loadDomains() async -> [String: String] {
        if let cache { return cache }
        do {
            let rows: [Row] = try await SupabaseManager.shared.client
                .from("company_domains")
                .select("name_normalized, domain")
                .execute()
                .value
            let map = Dictionary(rows.map { ($0.nameNormalized, $0.domain) }, uniquingKeysWith: { first, _ in first })
            cache = map
            return map
        } catch {
            return [:]
        }
    }
}
