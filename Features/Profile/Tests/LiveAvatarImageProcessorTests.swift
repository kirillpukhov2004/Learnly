//
//  LiveAvatarImageProcessorTests.swift
//  ProfileTests
//
//  Created by Kirill Pukhov on 18.12.2026.
//

import Foundation
import Testing
import UIKit
@testable import Profile
import ProfileInterface

@Suite
struct LiveAvatarImageProcessorTests {
    @Test("Downsamples oversized image preserving aspect ratio and staying under 2 MB")
    func downsamplesOversizedImage() throws {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 2400, height: 1200), format: format)
        let sourceImage = renderer.image { context in
            UIColor.systemTeal.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 2400, height: 1200))
        }
        let pngData = try #require(sourceImage.pngData())
        let sut = LiveAvatarImageProcessor()

        let jpegData = try sut.prepareJPEGData(from: pngData)

        #expect(!jpegData.isEmpty)
        #expect(jpegData.count <= LiveAvatarImageProcessor.maxFileSizeBytes)

        let decoded = try #require(UIImage(data: jpegData))
        let pixelWidth = decoded.size.width * decoded.scale
        let pixelHeight = decoded.size.height * decoded.scale
        #expect(pixelWidth <= LiveAvatarImageProcessor.maxDimension)
        #expect(pixelHeight <= LiveAvatarImageProcessor.maxDimension)
        #expect(abs(pixelWidth - 1024) <= 1)
        #expect(abs(pixelHeight - 512) <= 1)
    }

    @Test("Throws invalidImage for non-image data")
    func throwsInvalidImageForCorruptData() {
        let sut = LiveAvatarImageProcessor()

        #expect(throws: AvatarImageProcessingError.invalidImage) {
            _ = try sut.prepareJPEGData(from: Data("not-an-image".utf8))
        }
    }
}
