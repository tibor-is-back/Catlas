enum FlagEmoji {
    private static let countryCodeLength = 2
    private static let regionalIndicatorOffset: UInt32 = 127_397

    static func from(countryCode: String) -> String? {
        let scalars = countryCode.uppercased().unicodeScalars

        guard scalars.count == countryCodeLength,
              scalars.allSatisfy({ ("A"..."Z").contains($0) }) else {
            return nil
        }

        let flagScalars = scalars.compactMap { UnicodeScalar(regionalIndicatorOffset + $0.value) }

        return String(String.UnicodeScalarView(flagScalars))
    }
}
