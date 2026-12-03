import SwiftUI

enum DesignSystem {

    enum Colors {
        static let background = adaptive(
            light: 0xFAF9F6,
            dark: 0x121212
        )

        static let primaryText = Color.primary
        static let secondaryText = adaptive(
            light: 0x6E6A65,
            dark: 0x9E9A95
        )

        static let accent = adaptive(
            light: 0x6F655C,
            dark: 0xB8AA9C
        )

        static let imagePlaceholder = adaptive(
            light: 0xEDE9E3,
            dark: 0x252525
        )

        static let separator = adaptive(
            light: 0xE5E0DA,
            dark: 0x303030
        )

        static let tagBackground = adaptive(
            light: 0xEDE9E3,
            dark: 0x2C2723
        )

        static let tagText = adaptive(
            light: 0x62574C,
            dark: 0xD4C5B6
        )

        static let error = Color.red

        private static func adaptive(light: UInt32,
                                     dark: UInt32) -> Color {
            Color(uiColor: UIColor { traits in
                    let hex = traits.userInterfaceStyle == .dark
                        ? dark
                        : light

                    return UIColor(
                        red: CGFloat((hex >> 16) & 0xFF) / 255,
                        green: CGFloat((hex >> 8) & 0xFF) / 255,
                        blue: CGFloat(hex & 0xFF) / 255,
                        alpha: 1
                    )
                }
            )
        }
    }

    enum Spacing {
        static let xSmall: CGFloat = 4
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let xLarge: CGFloat = 24
        static let xxLarge: CGFloat = 32
    }

    enum CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
    }

    enum Size {
        static let smallIcon: CGFloat = 12
        static let mediumIcon: CGFloat = 16
        static let largeIcon: CGFloat = 24
        static let xLargeIcon: CGFloat = 48
        static let breedImageWidthRatio: CGFloat = 0.3
        static let breedImageAspectRatio: CGFloat = 4 / 5
        // Large enough for the breed image at 3x on the widest phones.
        static let remoteImageMaxPixelSize: CGFloat = 600
    }

    enum Fonts {
        static let largeTitle = Font.largeTitle.weight(.bold)
        static let title = Font.title2.weight(.semibold)
        static let headline = Font.headline
        static let body = Font.body
        static let subheadline = Font.subheadline
        static let footnote = Font.footnote
        static let caption = Font.caption
        static let eyebrow = Font.caption2.weight(.semibold)
        static let tag = Font.caption.weight(.medium)
    }
}
