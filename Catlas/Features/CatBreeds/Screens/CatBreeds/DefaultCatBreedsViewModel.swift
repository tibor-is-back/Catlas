import Foundation
import Observation

@Observable
final class DefaultCatBreedsViewModel: CatBreedsViewModel {
    private static let rangeSeparator: Character = "-"
    private static let displayRangeSeparator = "–"

    private(set) var state = CatBreedsViewState()

    @ObservationIgnored private let interactor: any CatBreedsInteractor
    @ObservationIgnored private var loadTask: Task<Void, Never>?

    init(interactor: any CatBreedsInteractor) {
        self.interactor = interactor
    }

    isolated deinit {
        loadTask?.cancel()
    }

    func handle(event: CatBreedsViewEvent) {
        switch event {
        case .viewAppeared:
            guard loadTask == nil else {
                return
            }

            loadFirstPage()

        case .retryTapped:
            loadFirstPage()

        case .nextPageRequested:
            loadNextPage()
        }
    }

    // MARK: - Loading

    private func loadFirstPage() {
        loadTask?.cancel()
        state.content = .loading

        loadTask = Task { [weak self, interactor] in
            do {
                let breeds = try await interactor.loadNextPage()

                guard let self, !Task.isCancelled else {
                    return
                }

                state.content = breeds.isEmpty
                    ? .empty
                    : .loaded(breeds.map(Self.viewData),
                              pagination: nextPagination)
            } catch is CancellationError {
                return
            } catch {
                guard let self, !Task.isCancelled else {
                    return
                }

                state.content = .error
            }
        }
    }

    private func loadNextPage() {
        guard case .loaded(let breeds, let pagination) = state.content,
              pagination == .idle || pagination == .error else {
            return
        }

        loadTask?.cancel()
        state.content = .loaded(breeds,
                                pagination: .loading)

        loadTask = Task { [weak self, interactor] in
            do {
                let newBreeds = try await interactor.loadNextPage()

                guard let self, !Task.isCancelled else {
                    return
                }

                state.content = .loaded(breeds + newBreeds.map(Self.viewData),
                                        pagination: nextPagination)
            } catch is CancellationError {
                return
            } catch {
                guard let self, !Task.isCancelled else {
                    return
                }

                state.content = .loaded(breeds,
                                        pagination: .error)
            }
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
