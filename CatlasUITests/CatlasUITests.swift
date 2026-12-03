import XCTest

final class CatlasUITests: XCTestCase {
    private static let timeout: TimeInterval = 5

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLaunchShowsBreedsList() {
        // Given
        let app = XCUIApplication()
        app.launchArguments = ["uiTesting"]

        // When
        app.launch()

        // Then
        XCTAssertTrue(app.collectionViews["catBreeds.list"].waitForExistence(timeout: Self.timeout))
        XCTAssertTrue(app.staticTexts["Abyssinian"].exists)
    }

    @MainActor
    func testBreedsListPassesAccessibilityAudit() throws {
        // Given
        let app = XCUIApplication()
        app.launchArguments = ["uiTesting"]
        app.launch()
        XCTAssertTrue(app.collectionViews["catBreeds.list"].waitForExistence(timeout: Self.timeout))

        // When / Then
        // Contrast is skipped: the flag emoji's white stripes on the light background always fail it,
        // and the audit does not name the element, so the exception cannot be scoped to the flag.
        try app.performAccessibilityAudit(for: XCUIAccessibilityAuditType.all.subtracting(.contrast))
    }
}
