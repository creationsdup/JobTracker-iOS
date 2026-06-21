import Foundation

enum APIError: Error {
    case notImplemented
    case invalidResponse
    case decodingFailed
    case network(Error)
}
