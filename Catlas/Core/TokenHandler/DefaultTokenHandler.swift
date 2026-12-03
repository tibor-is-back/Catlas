import Foundation

nonisolated struct DefaultTokenHandler: TokenHandler {
    private let apiKey: String

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    func authorize(_ request: URLRequest) -> URLRequest {
        var request = request
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        return request
    }
}
