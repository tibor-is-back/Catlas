import ImageIO
import UIKit

/// Downloads images through `URLSession` (which keeps the HTTP disk cache), downsamples them
/// off the main actor and keeps the decoded results in memory.
// `@unchecked Sendable` is safe: `NSCache` is thread-safe, and the other properties are immutable and Sendable.
nonisolated final class DefaultImageLoader: ImageLoader, @unchecked Sendable {
    private let session: URLSession
    private let maxPixelSize: CGFloat
    private let cache = NSCache<NSURL, UIImage>()

    init(maxPixelSize: CGFloat,
         session: URLSession = .shared) {
        self.maxPixelSize = maxPixelSize
        self.session = session
    }

    @concurrent
    func loadImage(from url: URL) async throws -> UIImage {
        if let cachedImage = cache.object(forKey: url as NSURL) {
            return cachedImage
        }

        let (data, _) = try await session.data(from: url)

        guard let image = downsampledImage(from: data) else {
            throw ImageLoaderError.invalidImageData
        }

        cache.setObject(image,
                        forKey: url as NSURL)

        return image
    }

    private func downsampledImage(from data: Data) -> UIImage? {
        let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary

        guard let source = CGImageSourceCreateWithData(data as CFData,
                                                       sourceOptions) else {
            return nil
        }

        let thumbnailOptions = [kCGImageSourceCreateThumbnailFromImageAlways: true,
                                kCGImageSourceShouldCacheImmediately: true,
                                kCGImageSourceCreateThumbnailWithTransform: true,
                                kCGImageSourceThumbnailMaxPixelSize: maxPixelSize] as CFDictionary

        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source,
                                                                0,
                                                                thumbnailOptions) else {
            return nil
        }

        return UIImage(cgImage: cgImage)
    }
}
