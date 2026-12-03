import SwiftUI

struct CatBreedCell: View {
    private enum Symbol {
        static let lifeSpan = "clock"
        static let weight = "scalemass"
    }

    let viewData: CatBreedViewData

    var body: some View {
        VStack(alignment: .leading,
               spacing: DesignSystem.Spacing.large) {
            HStack(alignment: .top,
                   spacing: DesignSystem.Spacing.large) {
                Color.clear
                    .aspectRatio(DesignSystem.Size.breedImageAspectRatio,
                                 contentMode: .fit)
                    .overlay {
                        RemoteImage(url: viewData.imageURL)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.large))
                    .containerRelativeFrame(.horizontal) { width, _ in
                        width * DesignSystem.Size.breedImageWidthRatio
                    }
                    .accessibilityHidden(true)

                VStack(alignment: .leading,
                       spacing: DesignSystem.Spacing.small) {
                    if let breedGroup = viewData.breedGroup {
                        Text(breedGroup)
                            .font(DesignSystem.Fonts.eyebrow)
                            .textCase(.uppercase)
                            .foregroundStyle(DesignSystem.Colors.accent)
                    }

                    Text(viewData.name)
                        .font(DesignSystem.Fonts.title)
                        .foregroundStyle(DesignSystem.Colors.primaryText)

                    if let origin = viewData.origin {
                        Text(origin)
                            .font(DesignSystem.Fonts.body)
                            .foregroundStyle(DesignSystem.Colors.primaryText)
                    }

                    HStack(spacing: DesignSystem.Spacing.large) {
                        if let lifeSpan = viewData.lifeSpan {
                            Label(lifeSpan,
                                  systemImage: Symbol.lifeSpan)
                        }

                        if let weight = viewData.weight {
                            Label(weight,
                                  systemImage: Symbol.weight)
                        }
                    }
                    .font(DesignSystem.Fonts.subheadline)
                    .foregroundStyle(DesignSystem.Colors.primaryText)

                    if let description = viewData.description {
                        Text(description)
                            .font(DesignSystem.Fonts.body)
                            .foregroundStyle(DesignSystem.Colors.secondaryText)
                    }
                }
            }

            TagsCarouselView(tags: viewData.temperaments)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("catBreeds.breedCell")
    }
}

#Preview("Light") {
    CatBreedCell(viewData: CatBreedsPreviewData.abyssinian)
        .padding()
        .background(DesignSystem.Colors.background)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    CatBreedCell(viewData: CatBreedsPreviewData.abyssinian)
        .padding()
        .background(DesignSystem.Colors.background)
        .preferredColorScheme(.dark)
}

#Preview("Missing data") {
    CatBreedCell(viewData: CatBreedsPreviewData.minimal)
        .padding()
        .background(DesignSystem.Colors.background)
}
