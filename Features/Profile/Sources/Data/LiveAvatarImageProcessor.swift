//
//  LiveAvatarImageProcessor.swift
//  Profile
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import ImageIO
import UIKit
import ProfileInterface

public struct LiveAvatarImageProcessor: AvatarImageProcessor {
    public static let maxDimension: CGFloat = 1024
    public static let maxFileSizeBytes: Int = 2_000_000
    private static let compressionQualities: [CGFloat] = [0.85, 0.75, 0.65, 0.55, 0.45, 0.35, 0.25]
    private static let fallbackDimensions: [CGFloat] = [maxDimension, 768, 512]

    public init() {}

    public func prepareJPEGData(from rawData: Data) throws -> Data {
        guard let source = CGImageSourceCreateWithData(rawData as CFData, nil),
              CGImageSourceGetCount(source) > 0 else {
            throw AvatarImageProcessingError.invalidImage
        }

        for dimensionLimit in Self.fallbackDimensions {
            let options: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: Int(dimensionLimit),
                kCGImageSourceShouldCacheImmediately: true
            ]
            guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
                  cgImage.width > 0,
                  cgImage.height > 0 else {
                throw AvatarImageProcessingError.invalidImage
            }

            let normalized = Self.renderOpaqueImage(from: cgImage)
            if let jpegData = Self.compressedJPEGData(for: normalized) {
                return jpegData
            }
        }

        throw AvatarImageProcessingError.exceedsSizeLimit
    }
}

private extension LiveAvatarImageProcessor {
    static func renderOpaqueImage(from cgImage: CGImage) -> UIImage {
        let targetSize = CGSize(width: cgImage.width, height: cgImage.height)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = true

        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        return renderer.image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: targetSize))
            UIImage(cgImage: cgImage).draw(in: CGRect(origin: .zero, size: targetSize))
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
