import Foundation
import Testing
@testable import Catlas

struct CatBreedMapperTests {
    @Test func firstPageCalculatesTotalPagesAndHasNextPage() throws {
        // Given
        let response = try makeResponse(headers: makeHeaders(count: 107,
                                                             page: 0,
                                                             limit: 12))

        // When
        let page = try CatBreedMapper.map(response)

        // Then
        #expect(page.page == 0)
        #expect(page.totalPages == 9)
        #expect(page.hasNextPage)
    }

    @Test func lastPageHasNoNextPage() throws {
        // Given
        let response = try makeResponse(headers: makeHeaders(count: 107,
                                                             page: 8,
                                                             limit: 12))

        // When
        let page = try CatBreedMapper.map(response)

        // Then
        #expect(!page.hasNextPage)
    }

    @Test func breedFieldsAreMappedToDomainModel() throws {
        // Given
        let dto = CatBreedDTO(id: "abys",
                              name: "Abyssinian",
                              breedGroup: "Short-haired",
                              origin: "Egypt",
                              countryCode: "EG",
                              lifeSpan: "14-17",
                              weight: CatBreedDTO.WeightDTO(metric: "3.6-5.4"),
                              description: "Elegant cat.",
                              temperament: "Active, Energetic ,Curious",
                              image: CatBreedDTO.ImageDTO(url: "https://cdn2.thecatapi.com/images/KWdLHmOqc.jpg"))
        let response = try makeResponse(body: [dto],
                                        headers: makeHeaders(count: 1,
                                                             page: 0,
                                                             limit: 12))

        // When
        let breed = try #require(try CatBreedMapper.map(response).items.first)

        // Then
        #expect(breed.id == "abys")
        #expect(breed.name == "Abyssinian")
        #expect(breed.breedGroup == "Short-haired")
        #expect(breed.origin == "Egypt")
        #expect(breed.countryCode == "EG")
        #expect(breed.lifeSpan == "14-17")
        #expect(breed.weight == "3.6-5.4")
        #expect(breed.description == "Elegant cat.")
        #expect(breed.temperaments == ["Active", "Energetic", "Curious"])
        #expect(breed.imageURL == URL(string: "https://cdn2.thecatapi.com/images/KWdLHmOqc.jpg"))
    }

    @Test func missingOptionalFieldsMapToEmptyValues() throws {
        // Given
        let dto = CatBreedDTO(id: "aege",
                              name: "Aegean",
                              breedGroup: nil,
                              origin: nil,
                              countryCode: nil,
                              lifeSpan: nil,
                              weight: nil,
                              description: nil,
                              temperament: nil,
                              image: nil)
        let response = try makeResponse(body: [dto],
                                        headers: makeHeaders(count: 1,
                                                             page: 0,
                                                             limit: 12))

        // When
        let breed = try #require(try CatBreedMapper.map(response).items.first)

        // Then
        #expect(breed.weight == nil)
        #expect(breed.temperaments.isEmpty)
        #expect(breed.imageURL == nil)
    }

    @Test func missingPaginationHeaderThrowsInvalidResponse() throws {
        // Given
        let response = try makeResponse(headers: [:])

        // When
        let error = #expect(throws: NetworkError.self) {
            try CatBreedMapper.map(response)
        }

        // Then
        guard case .invalidResponse? = error else {
            Issue.record("Expected invalidResponse, got \(String(describing: error))")
            return
        }
    }

    private func makeHeaders(count: Int,
                             page: Int,
                             limit: Int) -> [String: String] {
        ["pagination-count": String(count),
         "pagination-page": String(page),
         "pagination-limit": String(limit)]
    }

    private func makeResponse(body: [CatBreedDTO] = [],
                              headers: [String: String]) throws -> APIResponse<[CatBreedDTO]> {
        let url = try #require(URL(string: "https://example.com"))
        let httpResponse = try #require(HTTPURLResponse(url: url,
                                                        statusCode: 200,
                                                        httpVersion: nil,
                                                        headerFields: headers))

        return APIResponse(body: body,
                           response: httpResponse)
    }
}
