protocol CatBreedsInteractor {
    var hasNextPage: Bool { get }

    func loadNextPage() async throws -> [CatBreed]
}
