import Testing
@testable import Catlas

@MainActor
struct PageHandlerTests {
    @Test func resetAfterLastPageRestartsFromFirstPage() {
        // Given
        var pageHandler = PageHandler(limit: 12)
        pageHandler.advance(page: 0,
                            hasNextPage: false)
        #expect(pageHandler.nextPage == nil)

        // When
        pageHandler.reset()

        // Then
        #expect(pageHandler.nextPage == 0)
    }
}
