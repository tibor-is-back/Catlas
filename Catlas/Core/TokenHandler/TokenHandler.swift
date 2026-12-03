import Foundation

nonisolated protocol TokenHandler: Sendable {
    func authorize(_ request: URLRequest) -> URLRequest
}
