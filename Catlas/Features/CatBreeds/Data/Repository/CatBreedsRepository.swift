nonisolated protocol CatBreedsRepository: Sendable {
    func fetchBreeds(page: Int,
                     limit: Int) async throws -> Page<CatBreed>
}
