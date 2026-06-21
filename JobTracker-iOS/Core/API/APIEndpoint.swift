import Foundation

struct APIEndpoint {
    let path: String
    let method: String

    static func applications() -> APIEndpoint {
        APIEndpoint(path: "/applications", method: "GET")
    }
}
