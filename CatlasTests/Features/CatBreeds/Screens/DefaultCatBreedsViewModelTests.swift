import Foundation
import Testing
@testable import Catlas

@MainActor
struct DefaultCatBreedsViewModelTests {
    @Test func viewAppearedShowsFormattedFirstPage() async {
        // Given
        let interactor = MockCatBreedsInteractor(results: [.success([makeBreed(id: "abys")])])
        let viewModel = DefaultCatBreedsViewModel(interactor: interactor)

        // When
        await viewModel.handle(event: .viewAppeared)

        // Then
        #expect(viewModel.state.content == .loaded([CatBreedViewData(id: "abys",
                                                                     name: "Abyssinian",
                                                                     breedGroup: "Short-haired",
                                                                     origin: "Egypt",
                                                                     flag: "🇪🇬",
                                                                     lifeSpan: "14–17 yrs",
                                                                     weight: "3.6–5.4 kg",
                                                                     description: "Elegant cat.",
                                                                     temperaments: ["Active", "Curious"],
                                                                     imageURL: URL(string: "https://example.com/abys.jpg"))],
                                                   pagination: .idle))
    }

    @Test func emptyFirstPageShowsEmpty() async {
        // Given
        let interactor = MockCatBreedsInteractor(results: [.success([])])
        let viewModel = DefaultCatBreedsViewModel(interactor: interactor)

        // When
        await viewModel.handle(event: .viewAppeared)

        // Then
        #expect(viewModel.state.content == .empty)
    }

    @Test func firstPageFailureShowsError() async {
        // Given
        let interactor = MockCatBreedsInteractor(results: [.failure(.noConnection)])
        let viewModel = DefaultCatBreedsViewModel(interactor: interactor)

        // When
        await viewModel.handle(event: .viewAppeared)

        // Then
        #expect(viewModel.state.content == .error)
    }

    @Test func retryAfterFailureShowsBreeds() async {
        // Given
        let interactor = MockCatBreedsInteractor(results: [.failure(.noConnection),
                                                           .success([makeBreed(id: "abys")])])
        let viewModel = DefaultCatBreedsViewModel(interactor: interactor)
        await viewModel.handle(event: .viewAppeared)

        // When
        await viewModel.handle(event: .retryTapped)

        // Then
        #expect(loadedIDs(viewModel) == ["abys"])
    }

    @Test func viewAppearedAgainAfterLoadDoesNotReload() async {
        // Given
        let interactor = MockCatBreedsInteractor(results: [.success([makeBreed(id: "abys")])])
        let viewModel = DefaultCatBreedsViewModel(interactor: interactor)
        await viewModel.handle(event: .viewAppeared)

        // When
        await viewModel.handle(event: .viewAppeared)

        // Then
        #expect(loadedIDs(viewModel) == ["abys"])
        #expect(interactor.loadCount == 1)
    }

    @Test func nextPageAppendsBreedsAndFinishesOnLastPage() async {
        // Given
        let interactor = MockCatBreedsInteractor(results: [.success([makeBreed(id: "abys")]),
                                                           .success([makeBreed(id: "aege")])])
        let viewModel = DefaultCatBreedsViewModel(interactor: interactor)
        await viewModel.handle(event: .viewAppeared)
        interactor.hasNextPage = false

        // When
        await viewModel.handle(event: .nextPageRequested)

        // Then
        #expect(loadedIDs(viewModel) == ["abys", "aege"])
        #expect(pagination(viewModel) == .finished)
    }

    @Test func nextPageFailureKeepsBreedsAndShowsPaginationError() async {
        // Given
        let interactor = MockCatBreedsInteractor(results: [.success([makeBreed(id: "abys")]),
                                                           .failure(.noConnection)])
        let viewModel = DefaultCatBreedsViewModel(interactor: interactor)
        await viewModel.handle(event: .viewAppeared)

        // When
        await viewModel.handle(event: .nextPageRequested)

        // Then
        #expect(loadedIDs(viewModel) == ["abys"])
        #expect(pagination(viewModel) == .error)
    }

    // MARK: - Helpers

    private func loadedViewData(_ viewModel: DefaultCatBreedsViewModel) -> [CatBreedViewData] {
        guard case .loaded(let breeds, _) = viewModel.state.content else {
            return []
        }

        return breeds
    }

    private func loadedIDs(_ viewModel: DefaultCatBreedsViewModel) -> [String] {
        loadedViewData(viewModel).map(\.id)
    }

    private func pagination(_ viewModel: DefaultCatBreedsViewModel) -> CatBreedsViewState.Pagination? {
        guard case .loaded(_, let pagination) = viewModel.state.content else {
            return nil
        }

        return pagination
    }

    private func makeBreed(id: String) -> CatBreed {
        CatBreed(id: id,
                 name: id == "abys" ? "Abyssinian" : "Aegean",
                 breedGroup: "Short-haired",
                 origin: "Egypt",
                 countryCode: "EG",
                 lifeSpan: "14 - 17",
                 weight: "3.6 - 5.4",
                 description: "Elegant cat.",
                 temperaments: ["Active", "Curious"],
                 imageURL: URL(string: "https://example.com/\(id).jpg"))
    }
}

@MainActor
private final class MockCatBreedsInteractor: CatBreedsInteractor {
    var hasNextPage = true
    private(set) var loadCount = 0
    private var results: [Result<[CatBreed], NetworkError>]

    init(results: [Result<[CatBreed], NetworkError>]) {
        self.results = results
    }

    func loadNextPage() async throws -> [CatBreed] {
        loadCount += 1

        guard !results.isEmpty else {
            throw NetworkError.invalidResponse
        }

        return try results.removeFirst().get()
    }
}
