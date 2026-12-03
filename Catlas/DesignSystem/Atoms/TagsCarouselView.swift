import SwiftUI

struct TagsCarouselView: View {
    let tags: [String]

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: DesignSystem.Spacing.small) {
                ForEach(tags,
                        id: \.self) { tag in
                    Text(tag)
                        .font(DesignSystem.Fonts.tag)
                        .foregroundStyle(DesignSystem.Colors.tagText)
                        .padding(.horizontal,
                                 DesignSystem.Spacing.medium)
                        .padding(.vertical,
                                 DesignSystem.Spacing.xSmall)
                        .background(DesignSystem.Colors.tagBackground,
                                    in: Capsule())
                }
            }
        }
        .scrollIndicators(.hidden)
    }
}

#Preview("Light") {
    TagsCarouselView(tags: ["Active",
                            "Energetic",
                            "Independent",
                            "Intelligent"])
        .padding()
        .background(DesignSystem.Colors.background)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    TagsCarouselView(tags: ["Active",
                            "Energetic",
                            "Independent",
                            "Intelligent"])
        .padding()
        .background(DesignSystem.Colors.background)
        .preferredColorScheme(.dark)
}
