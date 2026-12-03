import Foundation
import Observation
import Testing
@testable import Catlas

@MainActor
@Suite(.timeLimit(.minutes(1)))
struct DefaultCatBreedsViewModelTests {
    @Test func viewAppearedShowsFormattedFirstPage() async {
        // Given
        let interactor = MockCatBreedsInteractor(results: [.success([makeBreed(id: "abys")])])
        let viewModel = DefaultCatBreedsViewModel(interactor: interactor)

        // When
        viewModel.handle(event: .viewAppeared)

        // Then
        await waitUntilNotLoading(viewModel)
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
        viewModel.handle(event: .viewAppeared)

        // Then
        await waitUntilNotLoading(viewModel)
        #expect(viewModel.state.content == .empty)
    }

    @Test func firstPageFailureShowsError() async {
        // Given
        let interactor = MockCatBreedsInteractor(results: [.failure(.noConnection)])
        let viewModel = DefaultCatBreedsViewModel(interactor: interactor)

        // When
        viewModel.handle(event: .viewAppeared)

        // Then
        await waitUntilNotLoading(viewModel)
        #expect(viewModel.state.content == .error)
    }

    @Test func retryAfterFailureShowsBreeds() async {
        // Given
        let interactor = MockCatBreedsInteractor(results: [.failure(.noConnection),
                                                           .success([makeBreed(id: "abys")])])
        let viewModel = DefaultCatBreedsViewModel(interactor: interactor)
        viewModel.handle(event: .viewAppeared)
        await waitUntilNotLoading(viewModel)

        // When
        viewModel.handle(event: .retryTapped)

        // Then
        await waitUntilNotLoading(viewModel)
        #expect(loadedIDs(viewModel) == ["abys"])
    }

    @Test func viewAppearedTwiceLoadsOnce() async {
        // Given
        let interactor = MockCatBreedsInteractor(results: [.success([makeBreed(id: "abys")])])
        let viewModel = DefaultCatBreedsViewModel(interactor: interactor)

        // When
        viewModel.handle(event: .viewAppeared)
        viewModel.handle(event: .viewAppeared)

        // Then
        await waitUntilNotLoading(viewModel)
        #expect(interactor.loadCount == 1)
        #expect(loadedIDs(viewModel) == ["abys"])
    }

    @Test func nextPageAppendsBreedsAndFinishesOnLastPage() async {
        // Given
        let interactor = MockCatBreedsInteractor(results: [.success([makeBreed(id: "abys")]),
                                                           .success([makeBreed(id: "aege")])])
        let viewModel = DefaultCatBreedsViewModel(interactor: interactor)
        viewModel.handle(event: .viewAppeared)
        await waitUntilNotLoading(viewModel)
        interactor.hasNextPage = false

        // When
        viewModel.handle(event: .nextPageRequested)

        // Then
        await waitUntil(viewModel) { pagination(of: $0) != .loading }
        #expect(loadedIDs(viewModel) == ["abys", "aege"])
        #expect(pagination(viewModel) == .finished)
    }

    @Test func nextPageFailureKeepsBreedsAndShowsPaginationError() async {
        // Given
        let interactor = MockCatBreedsInteractor(results: [.success([makeBreed(id: "abys")]),
                                                           .failure(.noConnection)])
        let viewModel = DefaultCatBreedsViewModel(interactor: interactor)
        viewModel.handle(event: .viewAppeared)
        await waitUntilNotLoading(viewModel)

        // When
        viewModel.handle(event: .nextPageRequested)

        // Then
        await waitUntil(viewModel) { pagination(of: $0) == .error }
        #expect(loadedIDs(viewModel) == ["abys"])
    }

    // MARK: - Helpers

    private func waitUntil(_ viewModel: DefaultCatBreedsViewModel,
                           _ condition: @escaping (CatBreedsViewState) -> Bool) async {
        for await state in Observations({ viewModel.state }) where condition(state) {
            return
        }
    }

    private func waitUntilNotLoading(_ viewModel: DefaultCatBreedsViewModel) async {
        await waitUntil(viewModel) { $0.content != .loading }
    }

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
        pagination(of: viewModel.state)
    }

    private func pagination(of state: CatBreedsViewState) -> CatBreedsViewState.Pagination? {
        guard case .loaded(_, let pagination) = state.content else {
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
