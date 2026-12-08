//
//  AvatarImageProcessor.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import UIKit

// MARK: - Error

public enum AvatarImageProcessingError: LocalizedError, Equatable, Sendable {
    case invalidImage
    case exceedsSizeLimit

    public var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Selected image could not be read."
        case .exceedsSizeLimit:
            return "Only JPEG and PNG images up to 2 MB are supported."
        }
    }
}

// MARK: - Protocol

public protocol AvatarImageProcessing: Sendable {
    func prepareJPEGData(from rawData: Data) throws -> Data
}

// MARK: - AvatarImageProcessor

public struct AvatarImageProcessor: AvatarImageProcessing {
    // MARK: - Constants

    public static let maxDimension: CGFloat = 1024
    public static let maxFileSizeBytes: Int = 2_000_000
    private static let compressionQualities: [CGFloat] = [0.85, 0.75, 0.65, 0.55, 0.45, 0.35, 0.25]
    private static let fallbackDimensions: [CGFloat] = [maxDimension, 768, 512]

    // MARK: - Lifecycle

    public init() {}

    // MARK: - AvatarImageProcessing

    public func prepareJPEGData(from rawData: Data) throws -> Data {
        guard let image = UIImage(data: rawData) else {
            throw AvatarImageProcessingError.invalidImage
        }

        let pixelWidth = image.size.width * image.scale
        let pixelHeight = image.size.height * image.scale
        guard pixelWidth > 0, pixelHeight > 0 else {
            throw AvatarImageProcessingError.invalidImage
        }

        for dimensionLimit in Self.fallbackDimensions {
            let resized = Self.renderNormalizedImage(
                image,
                pixelWidth: pixelWidth,
                pixelHeight: pixelHeight,
                maxDimension: dimensionLimit
            )
            if let jpegData = Self.compressedJPEGData(for: resized) {
                return jpegData
            }
        }

        throw AvatarImageProcessingError.exceedsSizeLimit
    }
}

// MARK: - Image Rendering & Compression

private extension AvatarImageProcessor {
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
