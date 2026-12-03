import Foundation
import Testing
@testable import Catlas

@MainActor
struct DefaultCatBreedsInteractorTests {
    private static let pageSize = 12

    @Test func firstLoadRequestsFirstPageAndReturnsItems() async throws {
        // Given
        let repository = MockCatBreedsRepository(results: [.success(makePage(ids: ["abys", "aege"],
                                                                             page: 0,
                                                                             hasNextPage: true))])
        let interactor = DefaultCatBreedsInteractor(repository: repository,
                                                    pageSize: Self.pageSize)

        // When
        let breeds = try await interactor.loadNextPage()

        // Then
        #expect(breeds.map(\.id) == ["abys", "aege"])
        #expect(await repository.requests == [.init(page: 0,
                                                    limit: Self.pageSize)])
        #expect(interactor.hasNextPage)
    }

    @Test func secondLoadRequestsFollowingPage() async throws {
        // Given
        let repository = MockCatBreedsRepository(results: [.success(makePage(ids: ["abys"],
                                                                             page: 0,
                                                                             hasNextPage: true)),
                                                           .success(makePage(ids: ["aege"],
                                                                             page: 1,
                                                                             hasNextPage: true))])
        let interactor = DefaultCatBreedsInteractor(repository: repository,
                                                    pageSize: Self.pageSize)
        _ = try await interactor.loadNextPage()

        // When
        let breeds = try await interactor.loadNextPage()

        // Then
        #expect(breeds.map(\.id) == ["aege"])
        #expect(await repository.requests.map(\.page) == [0, 1])
    }

    @Test func lastPageStopsFurtherRequests() async throws {
        // Given
        let repository = MockCatBreedsRepository(results: [.success(makePage(ids: ["abys"],
                                                                             page: 0,
                                                                             hasNextPage: false))])
        let interactor = DefaultCatBreedsInteractor(repository: repository,
                                                    pageSize: Self.pageSize)
        _ = try await interactor.loadNextPage()

        // When
        let breeds = try await interactor.loadNextPage()

        // Then
        #expect(!interactor.hasNextPage)
        #expect(breeds.isEmpty)
        #expect(await repository.requests.count == 1)
    }

    @Test func loadFailureRetriesSamePage() async throws {
        // Given
        let repository = MockCatBreedsRepository(results: [.failure(.noConnection),
                                                           .success(makePage(ids: ["abys"],
                                                                             page: 0,
                                                                             hasNextPage: true))])
        let interactor = DefaultCatBreedsInteractor(repository: repository,
                                                    pageSize: Self.pageSize)
        await #expect(throws: NetworkError.self) {
            try await interactor.loadNextPage()
        }

        // When
        let breeds = try await interactor.loadNextPage()

        // Then
        #expect(breeds.map(\.id) == ["abys"])
        #expect(await repository.requests.map(\.page) == [0, 0])
    }

    private func makePage(ids: [String],
                          page: Int,
                          hasNextPage: Bool) -> Page<CatBreed> {
        Page(items: ids.map(makeBreed),
             page: page,
             totalPages: page + (hasNextPage ? 2 : 1),
             hasNextPage: hasNextPage)
    }

    private func makeBreed(id: String) -> CatBreed {
        CatBreed(id: id,
                 name: id,
                 breedGroup: nil,
                 origin: nil,
                 countryCode: nil,
                 lifeSpan: nil,
                 weight: nil,
                 description: nil,
                 temperaments: [],
                 imageURL: nil)
    }
}

private actor MockCatBreedsRepository: CatBreedsRepository {
    struct Request: Equatable {
        let page: Int
        let limit: Int
    }

    private var results: [Result<Page<CatBreed>, NetworkError>]
    private(set) var requests: [Request] = []

    init(results: [Result<Page<CatBreed>, NetworkError>]) {
        self.results = results
    }

    func fetchBreeds(page: Int,
                     limit: Int) async throws -> Page<CatBreed> {
        requests.append(Request(page: page,
                                limit: limit))

        guard !results.isEmpty else {
            throw NetworkError.invalidResponse
        }

        return try results.removeFirst().get()
    }
}
