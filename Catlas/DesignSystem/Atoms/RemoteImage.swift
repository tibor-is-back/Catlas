import SwiftUI

struct RemoteImage: View {
    let url: URL?
    let loader: any ImageLoader

    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                DesignSystem.Colors.imagePlaceholder
                    .overlay {
                        Image(systemName: "pawprint.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: DesignSystem.Size.largeIcon,
                                   height: DesignSystem.Size.largeIcon)
                            .foregroundStyle(DesignSystem.Colors.accent)
                    }
            }
        }
        .task(id: url) {
            await loadImage()
        }
    }

    private func loadImage() async {
        guard let url else {
            image = nil
            return
        }

        do {
            image = try await loader.loadImage(from: url)
        } catch {
            // A failed or cancelled image keeps the placeholder: the image is decorative.
            image = nil
        }
    }
}

#Preview("Loaded light") {
    RemoteImage(url: URL(string: "https://cdn2.thecatapi.com/images/KWdLHmOqc.jpg"),
                loader: DefaultImageLoader(maxPixelSize: DesignSystem.Size.remoteImageMaxPixelSize))
        .frame(width: 160,
               height: 200)
        .preferredColorScheme(.light)
}

#Preview("Placeholder light") {
    RemoteImage(url: nil,
                loader: DefaultImageLoader(maxPixelSize: DesignSystem.Size.remoteImageMaxPixelSize))
        .frame(width: 160,
               height: 200)
        .preferredColorScheme(.light)
}

#Preview("Placeholder dark") {
    RemoteImage(url: nil,
                loader: DefaultImageLoader(maxPixelSize: DesignSystem.Size.remoteImageMaxPixelSize))
        .frame(width: 160,
               height: 200)
        .preferredColorScheme(.dark)
}
