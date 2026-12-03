struct CatBreedsViewState: Equatable {
    var content: Content = .loading

    enum Content: Equatable {
        case loading
        case loaded([CatBreedViewData], pagination: Pagination = .idle)
        case empty
        case error
    }

    enum Pagination: Hashable {
        case idle
        case loading
        case error
        case finished
    }
}
