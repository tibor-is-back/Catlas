/// Returns a single page of fixed breeds, so UI tests do not depend on the network.
nonisolated final class MockCatBreedsRepository: CatBreedsRepository {
    private static let breeds = [CatBreed(id: "abys",
                                          name: "Abyssinian",
                                          breedGroup: "Short-haired",
                                          origin: "Egypt",
                                          countryCode: "EG",
                                          lifeSpan: "14 - 17",
                                          weight: "3 - 5",
                                          description: "Active and playful cat.",
                                          temperaments: ["Active", "Curious"],
                                          imageURL: nil),
                                 CatBreed(id: "aege",
                                          name: "Aegean",
                                          breedGroup: "Semi-longhair",
                                          origin: "Greece",
                                          countryCode: "GR",
                                          lifeSpan: "9 - 12",
                                          weight: "3 - 5",
                                          description: "Natural breed from the Greek islands.",
                                          temperaments: ["Affectionate", "Social"],
                                          imageURL: nil)]

    func fetchBreeds(page: Int,
                     limit: Int) async throws -> Page<CatBreed> {
        Page(items: Self.breeds,
             page: page,
             totalPages: 1,
             hasNextPage: false)
    }
}
