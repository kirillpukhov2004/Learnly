//
//  AvatarImageProcessorTests.swift
//  LearnlyTests
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import Testing
import UIKit
@testable import Learnly

@Suite
struct AvatarImageProcessorTests {
    @Test("Large image is resized to max 1024px edge, encoded as JPEG, and within 2 MB")
    func largeImageIsResizedAndCompressed() throws {
        let sourceSize = CGSize(width: 2400, height: 1800)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: sourceSize, format: format)
        let sourceImage = renderer.image { context in
            UIColor.systemBlue.setFill()
            context.fill(CGRect(origin: .zero, size: sourceSize))
            UIColor.systemOrange.setFill()
            context.fill(CGRect(x: 200, y: 200, width: 1200, height: 900))
        }
        let rawPNG = try #require(sourceImage.pngData())

        let processor = AvatarImageProcessor()
        let outputData = try processor.prepareJPEGData(from: rawPNG)

        #expect(outputData.count <= AvatarImageProcessor.maxFileSizeBytes)
        #expect(Array(outputData.prefix(2)) == [0xFF, 0xD8])

        let decodedImage = try #require(UIImage(data: outputData))
        let decodedWidth = decodedImage.size.width * decodedImage.scale
        let decodedHeight = decodedImage.size.height * decodedImage.scale
        #expect(decodedWidth == 1024)
        #expect(decodedHeight == 768)
    }

    @Test("Invalid image bytes throw invalidImage error")
    func invalidDataThrowsInvalidImage() {
        let invalidData = Data("not-an-image".utf8)

        let processor = AvatarImageProcessor()
        #expect(throws: AvatarImageProcessingError.invalidImage) {
            try processor.prepareJPEGData(from: invalidData)
        }
    }
}
