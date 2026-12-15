//
//  AvatarImageProcessor.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import UIKit
import ProfileInterface

public struct LiveAvatarImageProcessor: AvatarImageProcessor {
    public static let maxDimension: CGFloat = 1024
    public static let maxFileSizeBytes: Int = 2_000_000
    private static let compressionQualities: [CGFloat] = [0.85, 0.75, 0.65, 0.55, 0.45, 0.35, 0.25]
    private static let fallbackDimensions: [CGFloat] = [maxDimension, 768, 512]

    public init() {}

    public func prepareJPEGData(from rawData: Data) throws -> Data {
        guard let image = UIImage(data: rawData) else {
            throw AvatarImageProcessingError.invalidImage
        }

        let pixelWidth = image.size.width * image.scale
        let pixelHeight = image.size.height * image.scale
        guard pixelWidth > 0, pixelHeight > 0 else {
            throw AvatarImageProcessingError.invalidImage
        }

        for dimensionLimit in LiveAvatarImageProcessor.fallbackDimensions {
            let resized = LiveAvatarImageProcessor.renderNormalizedImage(
                image,
                pixelWidth: pixelWidth,
                pixelHeight: pixelHeight,
                maxDimension: dimensionLimit
            )
            if let jpegData = LiveAvatarImageProcessor.compressedJPEGData(for: resized) {
                return jpegData
            }
        }

        throw AvatarImageProcessingError.exceedsSizeLimit
    }
}

private extension LiveAvatarImageProcessor {
    static func renderNormalizedImage(
        _ image: UIImage,
        pixelWidth: CGFloat,
        pixelHeight: CGFloat,
        maxDimension: CGFloat
    ) -> UIImage {
        let longestEdge = max(pixelWidth, pixelHeight)
        let scaleRatio = longestEdge > maxDimension ? maxDimension / longestEdge : 1
        let targetSize = CGSize(
            width: max(1, (pixelWidth * scaleRatio).rounded()),
            height: max(1, (pixelHeight * scaleRatio).rounded())
        )

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = true

        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        return renderer.image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: targetSize))
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }

    static func compressedJPEGData(for image: UIImage) -> Data? {
        for quality in compressionQualities {
            if let data = image.jpegData(compressionQuality: quality),
               data.count <= maxFileSizeBytes {
                return data
            }
        }
        return nil
    }
}
