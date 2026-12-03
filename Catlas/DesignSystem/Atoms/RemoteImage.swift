import SwiftUI

struct RemoteImage: View {
    let url: URL?

    var body: some View {
        AsyncImage(url: url) { phase in
            if let image = phase.image {
                image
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
    }
}

#Preview("Loaded light") {
    RemoteImage(url: URL(string: "https://cdn2.thecatapi.com/images/KWdLHmOqc.jpg"))
        .frame(width: 160,
               height: 200)
        .preferredColorScheme(.light)
}

#Preview("Placeholder light") {
    RemoteImage(url: nil)
        .frame(width: 160,
               height: 200)
        .preferredColorScheme(.light)
}

#Preview("Placeholder dark") {
    RemoteImage(url: nil)
        .frame(width: 160,
               height: 200)
        .preferredColorScheme(.dark)
}
