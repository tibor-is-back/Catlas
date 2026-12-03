import Foundation

nonisolated struct APIResponse<Body: Sendable>: Sendable {
    let body: Body
    let response: HTTPURLResponse

    func header(_ name: String) -> String? {
        response.value(forHTTPHeaderField: name)
    }
}
