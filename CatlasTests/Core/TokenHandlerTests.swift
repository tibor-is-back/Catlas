import Foundation
import Testing
@testable import Catlas

struct TokenHandlerTests {
    @Test func authorizeAddsApiKeyHeader() throws {
        // Given
        let apiKey = "test-api-key"
        let tokenHandler = DefaultTokenHandler(apiKey: apiKey)
        let url = try #require(URL(string: "https://example.com"))
        let request = URLRequest(url: url)

        // When
        let authorizedRequest = tokenHandler.authorize(request)

        // Then
        #expect(authorizedRequest.value(forHTTPHeaderField: "x-api-key") == apiKey)
    }
}
