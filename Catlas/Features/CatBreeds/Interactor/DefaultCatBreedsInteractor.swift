final class DefaultCatBreedsInteractor: CatBreedsInteractor {
    private let repository: any CatBreedsRepository
    private var pageHandler: PageHandler

    var hasNextPage: Bool {
        pageHandler.nextPage != nil
    }

    init(repository: any CatBreedsRepository,
         pageSize: Int) {
        self.repository = repository
        self.pageHandler = PageHandler(limit: pageSize)
    }

    func loadNextPage() async throws -> [CatBreed] {
        guard let nextPage = pageHandler.nextPage else {
            return []
        }

        let page = try await repository.fetchBreeds(page: nextPage,
                                                    limit: pageHandler.limit)
        pageHandler.advance(page: page.page,
                            hasNextPage: page.hasNextPage)

        return page.items
    }
}
