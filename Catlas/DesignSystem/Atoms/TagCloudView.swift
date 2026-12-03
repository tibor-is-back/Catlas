import SwiftUI

struct TagCloudView: View {
    let tags: [String]

    var body: some View {
        FlowLayout(spacing: DesignSystem.Spacing.small) {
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
}

private struct FlowLayout: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize,
                      subviews: Subviews,
                      cache: inout ()) -> CGSize {
        arrange(maxWidth: proposal.width ?? .infinity,
                subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect,
                       proposal: ProposedViewSize,
                       subviews: Subviews,
                       cache: inout ()) {
        let origins = arrange(maxWidth: bounds.width,
                              subviews: subviews).origins

        for (subview, origin) in zip(subviews, origins) {
            subview.place(at: CGPoint(x: bounds.minX + origin.x,
                                      y: bounds.minY + origin.y),
                          proposal: .unspecified)
        }
    }

    private func arrange(maxWidth: CGFloat,
                         subviews: Subviews) -> (size: CGSize, origins: [CGPoint]) {
        var origins: [CGPoint] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var rowHeight: CGFloat = 0
        var width: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)

            if currentX > 0 && currentX + size.width > maxWidth {
                currentX = 0
                currentY += rowHeight + spacing
                rowHeight = 0
            }

            origins.append(CGPoint(x: currentX,
                                   y: currentY))
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            width = max(width, currentX - spacing)
        }

        return (CGSize(width: width,
                       height: currentY + rowHeight),
                origins)
    }
}

#Preview("Light") {
    TagCloudView(tags: ["Active",
                        "Energetic",
                        "Independent",
                        "Intelligent",
                        "Gentle",
                        "Curious",
                        "Playful"])
        .padding()
        .background(DesignSystem.Colors.background)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    TagCloudView(tags: ["Active",
                        "Energetic",
                        "Independent",
                        "Intelligent",
                        "Gentle",
                        "Curious",
                        "Playful"])
        .padding()
        .background(DesignSystem.Colors.background)
        .preferredColorScheme(.dark)
}
