import SwiftUI

struct CatBreedCell: View {
    let viewData: CatBreedViewData
    let imageLoader: any ImageLoader

    var body: some View {
        VStack(alignment: .leading,
               spacing: DesignSystem.Spacing.large) {
            HStack(alignment: .top,
                   spacing: DesignSystem.Spacing.large) {
                Color.clear
                    .aspectRatio(DesignSystem.Size.breedImageAspectRatio,
                                 contentMode: .fit)
                    .fixedSize(horizontal: false,
                               vertical: true)
                    .overlay {
                        RemoteImage(url: viewData.imageURL,
                                    loader: imageLoader)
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
                        HStack(spacing: DesignSystem.Spacing.xSmall) {
                            if let flag = viewData.flag {
                                // Decorative: the country name next to it already says the same.
                                Text(flag)
                                    .accessibilityHidden(true)
                            }

                            Text(origin)
                        }
                        .font(DesignSystem.Fonts.body)
                        .foregroundStyle(DesignSystem.Colors.primaryText)
                    }

                    VStack(alignment: .leading,
                           spacing: DesignSystem.Spacing.small) {
                        if let lifeSpan = viewData.lifeSpan {
                            HStack(spacing: DesignSystem.Spacing.small) {
                                Image(systemName: "clock")
                                    .font(DesignSystem.Fonts.caption)

                                Text(lifeSpan)
                            }
                        }

                        if let weight = viewData.weight {
                            HStack(spacing: DesignSystem.Spacing.small) {
                                Image(systemName: "scalemass")
                                    .font(DesignSystem.Fonts.caption)

                                Text(weight)
                            }
                        }
                    }
                    .font(DesignSystem.Fonts.subheadline)
                    .foregroundStyle(DesignSystem.Colors.primaryText)
                }
                // Lets the texts wrap instead of truncating at large Dynamic Type sizes.
                .fixedSize(horizontal: false,
                           vertical: true)
            }

            if let description = viewData.description {
                Text(description)
                    .font(DesignSystem.Fonts.body)
                    .foregroundStyle(DesignSystem.Colors.secondaryText)
            }

            TagCloudView(tags: viewData.temperaments)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("catBreeds.breedCell")
    }
}

#Preview("Light") {
    CatBreedCell(viewData: CatBreedsPreviewData.abyssinian,
                 imageLoader: CatBreedsPreviewData.imageLoader)
        .padding()
        .background(DesignSystem.Colors.background)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    CatBreedCell(viewData: CatBreedsPreviewData.abyssinian,
                 imageLoader: CatBreedsPreviewData.imageLoader)
        .padding()
        .background(DesignSystem.Colors.background)
        .preferredColorScheme(.dark)
}

#Preview("Missing data") {
    CatBreedCell(viewData: CatBreedsPreviewData.minimal,
                 imageLoader: CatBreedsPreviewData.imageLoader)
        .padding()
        .background(DesignSystem.Colors.background)
}
