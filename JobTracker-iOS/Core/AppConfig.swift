import Foundation

enum AppConfig {
    static var supabaseURL: URL {
        guard
            let raw = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
            let url = URL(string: raw)
        else {
            fatalError("Missing or invalid SUPABASE_URL — copy Config/Secrets.xcconfig.example to Config/Secrets.xcconfig and fill in your project values.")
        }
        return url
    }

    static var supabaseAnonKey: String {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String, !key.isEmpty else {
            fatalError("Missing SUPABASE_ANON_KEY — copy Config/Secrets.xcconfig.example to Config/Secrets.xcconfig and fill in your project values.")
        }
        return key
    }
}
