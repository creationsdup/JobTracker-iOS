import Foundation

final class APIClient {
    static let shared = APIClient()

    private init() {}

    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        throw APIError.notImplemented
    }
}
