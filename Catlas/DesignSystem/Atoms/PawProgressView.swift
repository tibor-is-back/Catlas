import SwiftUI

struct PawProgressView: View {
    var size: CGFloat = DesignSystem.Size.largeIcon

    var body: some View {
        Image(systemName: "pawprint.circle")
            .resizable()
            .scaledToFit()
            .frame(width: size,
                   height: size)
            .foregroundStyle(DesignSystem.Colors.accent)
            .symbolEffect(.rotate,
                          options: .repeat(.continuous))
            .accessibilityLabel(Text("designSystem.progressView.accessibilityLabel"))
    }
}

#Preview("Light") {
    PawProgressView()
        .padding()
        .background(DesignSystem.Colors.background)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    PawProgressView()
        .padding()
        .background(DesignSystem.Colors.background)
        .preferredColorScheme(.dark)
}

#Preview("Extra large") {
    PawProgressView(size: DesignSystem.Size.xLargeIcon)
        .padding()
        .background(DesignSystem.Colors.background)
}
