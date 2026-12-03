import Foundation

nonisolated final class DefaultAPIClient: APIClient {
    private static let successStatusCodes = 200..<300

    private let session: URLSession
    private let tokenHandler: any TokenHandler

    init(tokenHandler: any TokenHandler,
         session: URLSession = .shared) {
        self.tokenHandler = tokenHandler
        self.session = session
    }

    func request<Response: Decodable & Sendable>(_ urlRequest: URLRequest) async throws -> APIResponse<Response> {
        let authorizedRequest = tokenHandler.authorize(urlRequest)

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: authorizedRequest)
        } catch let error as CancellationError {
            throw error
        } catch let error as URLError {
            throw map(error)
        } catch {
            throw NetworkError.unknown(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        guard Self.successStatusCodes.contains(httpResponse.statusCode) else {
            throw NetworkError.serverError
        }

        do {
            let body = try JSONDecoder().decode(Response.self, from: data)

            return APIResponse(body: body,
                               response: httpResponse)
        } catch is DecodingError {
            throw NetworkError.decodingFailed
        } catch {
            throw NetworkError.unknown(error)
        }
    }

    private func map(_ urlError: URLError) -> Error {
        switch urlError.code {
        case .cancelled:
            CancellationError()
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
            NetworkError.noConnection
        case .timedOut:
            NetworkError.timeout
        default:
            NetworkError.unknown(urlError)
        }
    }
}
