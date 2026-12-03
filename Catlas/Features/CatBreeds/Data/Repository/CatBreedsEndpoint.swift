import Foundation

nonisolated enum CatBreedsEndpoint {
    private static let breedsPath = "breeds"
    private static let pageQueryName = "page"
    private static let limitQueryName = "limit"

    static func breeds(baseURL: URL,
                       page: Int,
                       limit: Int) -> URLRequest {
        let url = baseURL
            .appending(path: breedsPath)
            .appending(queryItems: [URLQueryItem(name: pageQueryName,
                                                 value: String(page)),
                                    URLQueryItem(name: limitQueryName,
                                                 value: String(limit))])

        return URLRequest(url: url)
    }
}
