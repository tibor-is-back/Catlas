import Foundation

nonisolated final class DefaultCatBreedsRepository: CatBreedsRepository {
    private let baseURL: URL
    private let apiClient: any APIClient

    init(baseURL: URL,
         apiClient: any APIClient) {
        self.baseURL = baseURL
        self.apiClient = apiClient
    }

    @concurrent
    func fetchBreeds(page: Int,
                     limit: Int) async throws -> Page<CatBreed> {
        let request = CatBreedsEndpoint.breeds(baseURL: baseURL,
                                               page: page,
                                               limit: limit)
        let response: APIResponse<[CatBreedDTO]> = try await apiClient.request(request)

        return try CatBreedMapper.map(response)
    }
}
