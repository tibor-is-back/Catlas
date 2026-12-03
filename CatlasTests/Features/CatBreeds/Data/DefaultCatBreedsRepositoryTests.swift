import Foundation
import Testing
@testable import Catlas

struct DefaultCatBreedsRepositoryTests {
    private static let breedsJSON = """
    [
        {
            "id": "abys",
            "name": "Abyssinian",
            "breed_group": "Short-haired",
            "image": { "url": "https://cdn2.thecatapi.com/images/KWdLHmOqc.jpg" }
        }
    ]
    """

    @Test func fetchBreedsRequestsPageAndReturnsMappedBreeds() async throws {
        // Given
        let baseURL = try #require(URL(string: "https://example.com/v1"))
        let apiClient = MockAPIClient(result: .success(MockAPIClient.Stub(data: Data(Self.breedsJSON.utf8),
                                                                          headers: ["pagination-count": "107",
                                                                                    "pagination-page": "2",
                                                                                    "pagination-limit": "12"])))
        let repository = DefaultCatBreedsRepository(baseURL: baseURL,
                                                    apiClient: apiClient)

        // When
        let page = try await repository.fetchBreeds(page: 2,
                                                    limit: 12)

        // Then
        let request = try #require(await apiClient.receivedRequest)
        #expect(request.url?.absoluteString == "https://example.com/v1/breeds?page=2&limit=12")
        #expect(page.items.map(\.id) == ["abys"])
        #expect(page.page == 2)
        #expect(page.hasNextPage)
    }

    @Test func fetchBreedsPropagatesClientError() async throws {
        // Given
        let baseURL = try #require(URL(string: "https://example.com/v1"))
        let apiClient = MockAPIClient(result: .failure(.noConnection))
        let repository = DefaultCatBreedsRepository(baseURL: baseURL,
                                                    apiClient: apiClient)

        // When
        let error = await #expect(throws: NetworkError.self) {
            try await repository.fetchBreeds(page: 0,
                                             limit: 12)
        }

        // Then
        guard case .noConnection? = error else {
            Issue.record("Expected noConnection, got \(String(describing: error))")
            return
        }
    }
}

private actor MockAPIClient: APIClient {
    struct Stub: Sendable {
        let data: Data
        let headers: [String: String]
    }

    private let result: Result<Stub, NetworkError>
    private(set) var receivedRequest: URLRequest?

    init(result: Result<Stub, NetworkError>) {
        self.result = result
    }

    func request<Response: Decodable & Sendable>(_ urlRequest: URLRequest) async throws -> APIResponse<Response> {
        receivedRequest = urlRequest
        let stub = try result.get()

        guard let url = urlRequest.url,
              let httpResponse = HTTPURLResponse(url: url,
                                                 statusCode: 200,
                                                 httpVersion: nil,
                                                 headerFields: stub.headers) else {
            throw NetworkError.invalidResponse
        }

        let body = try JSONDecoder().decode(Response.self,
                                            from: stub.data)

        return APIResponse(body: body,
                           response: httpResponse)
    }
}
