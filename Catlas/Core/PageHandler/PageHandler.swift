struct PageHandler {
    private static let firstPage = 0

    let limit: Int
    private(set) var nextPage: Int? = Self.firstPage

    mutating func advance(page: Int, hasNextPage: Bool) {
        nextPage = hasNextPage ? page + 1 : nil
    }

    mutating func reset() {
        nextPage = Self.firstPage
    }
}
