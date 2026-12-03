import Foundation
import Observation

@Observable
final class DefaultCatBreedsViewModel: CatBreedsViewModel {
    private static let rangeSeparator: Character = "-"
    private static let displayRangeSeparator = "–"

    private(set) var state = CatBreedsViewState()

    @ObservationIgnored private let interactor: any CatBreedsInteractor

    init(interactor: any CatBreedsInteractor) {
        self.interactor = interactor
    }

    func handle(event: CatBreedsViewEvent) async {
        switch event {
        case .viewAppeared:
            guard state.content == .loading else {
                return
            }

            await loadNextPage()

        case .retryTapped, .nextPageRequested:
            await loadNextPage()
        }
    }

    // MARK: - Loading

    private func loadNextPage() async {
        let breeds: [CatBreedViewData]

        if case .loaded(let loadedBreeds, let pagination) = state.content {
            guard pagination == .idle || pagination == .error else {
                return
            }

            breeds = loadedBreeds
            state.content = .loaded(breeds,
                                    pagination: .loading)
        } else {
            breeds = []
            state.content = .loading
        }

        do {
            let newBreeds = try await interactor.loadNextPage()
            let allBreeds = breeds + newBreeds.map(Self.viewData)

            state.content = allBreeds.isEmpty
                ? .empty
                : .loaded(allBreeds,
                          pagination: nextPagination)
        } catch is CancellationError {
            // The view cancelled the load: go back to a state the next appearance retries from.
            state.content = breeds.isEmpty
                ? .loading
                : .loaded(breeds,
                          pagination: .idle)
        } catch {
            state.content = breeds.isEmpty
                ? .error
                : .loaded(breeds,
                          pagination: .error)
        }
    }

    private var nextPagination: CatBreedsViewState.Pagination {
        interactor.hasNextPage ? .idle : .finished
    }

    // MARK: - Formatting

    private static func viewData(_ breed: CatBreed) -> CatBreedViewData {
        CatBreedViewData(id: breed.id,
                         name: breed.name,
                         breedGroup: breed.breedGroup,
                         origin: breed.origin,
                         flag: breed.countryCode.flatMap(FlagEmoji.from(countryCode:)),
                         lifeSpan: breed.lifeSpan.map {
                             String(format: String(localized: "catBreeds.catBreeds.lifeSpan"),
                                    displayRange($0))
                         },
                         weight: breed.weight.map {
                             String(format: String(localized: "catBreeds.catBreeds.weight"),
                                    displayRange($0))
                         },
                         description: breed.description,
                         temperaments: breed.temperaments,
                         imageURL: breed.imageURL)
    }

    private static func displayRange(_ range: String) -> String {
        range
            .split(separator: rangeSeparator)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .joined(separator: displayRangeSeparator)
    }
}
