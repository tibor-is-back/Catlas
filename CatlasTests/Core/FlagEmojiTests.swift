import Testing
@testable import Catlas

@MainActor
struct FlagEmojiTests {
    @Test(arguments: [("EG", "🇪🇬"),
                      ("gr", "🇬🇷"),
                      ("Us", "🇺🇸")])
    func validCountryCodeReturnsFlag(countryCode: String,
                                     expectedFlag: String) {
        // Given
        // A two-letter country code in any letter case.

        // When
        let flag = FlagEmoji.from(countryCode: countryCode)

        // Then
        #expect(flag == expectedFlag)
    }

    @Test(arguments: ["",
                      "E",
                      "USA",
                      "1A",
                      "É1"])
    func invalidCountryCodeReturnsNil(countryCode: String) {
        // Given
        // A country code that is not exactly two letters A–Z.

        // When
        let flag = FlagEmoji.from(countryCode: countryCode)

        // Then
        #expect(flag == nil)
    }
}
