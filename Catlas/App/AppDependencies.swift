import Foundation

final class AppDependencies {
    // The key is committed on purpose so reviewers can run the app without setup.
    private static let apiKey = "live_uM8YpXSqGlbc75edqzF2ZBJQKwGVKY11Vjp2oSmWxcUEfqVB2i0C7ssMGgLoJo6J"
    // Force unwrap is safe: the URL is a valid compile-time literal.
    private static let baseURL = URL(string: "https://api.thecatapi.com/v1")!
    private static let catBreedsPageSize = 12

    let imageLoader: any ImageLoader

    private let apiClient: any APIClient
    private let catBreedsRepository: any CatBreedsRepository

    init(isUITesting: Bool) {
        let tokenHandler = DefaultTokenHandler(apiKey: Self.apiKey)
        apiClient = DefaultAPIClient(tokenHandler: tokenHandler)
        imageLoader = DefaultImageLoader(maxPixelSize: DesignSystem.Size.remoteImageMaxPixelSize)
        catBreedsRepository = isUITesting
            ? MockCatBreedsRepository()
            : DefaultCatBreedsRepository(baseURL: Self.baseURL,
                                         apiClient: apiClient)
    }

    func makeCatBreedsViewModel() -> any CatBreedsViewModel {
        let interactor = DefaultCatBreedsInteractor(repository: catBreedsRepository,
                                                    pageSize: Self.catBreedsPageSize)

        return DefaultCatBreedsViewModel(interactor: interactor)
    }
}
