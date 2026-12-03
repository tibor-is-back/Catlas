import UIKit

nonisolated protocol ImageLoader: Sendable {
    func loadImage(from url: URL) async throws -> UIImage
}

nonisolated enum ImageLoaderError: Error {
    case invalidImageData
}
