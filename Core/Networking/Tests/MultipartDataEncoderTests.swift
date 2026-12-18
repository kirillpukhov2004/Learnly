//
//  MultipartDataEncoderTests.swift
//  NetworkingTests
//
//  Created by Kirill Pukhov on 18.12.2026.
//

import Foundation
import Testing
import Networking
import NetworkingInterface

@Suite
struct MultipartDataEncoderTests {
    @Test("Encodes text and file parts with CRLF boundaries and Content-Type header")
    func encodesPartsWithDeterministicBoundary() throws {
        let boundary = "TestBoundary123"
        let sut = MultipartDataEncoder(boundary: boundary)
        let url = try #require(URL(string: "https://example.test/upload"))
        var request = URLRequest(url: url)

        let parts = [
            MultipartData(name: "title", data: Data("Lesson 1".utf8)),
            MultipartData(
                name: "avatar",
                filename: "photo.png",
                mimeType: "image/png",
                data: Data("PNGDATA".utf8)
            )
        ]

        sut.encode(parts, into: &request)

        #expect(
            request.value(forHTTPHeaderField: "Content-Type")
                == "multipart/form-data; boundary=TestBoundary123"
        )

        let body = try #require(request.httpBody)
        let expected = [
            "--TestBoundary123",
            "Content-Disposition: form-data; name=\"title\"",
            "",
            "Lesson 1",
            "--TestBoundary123",
            "Content-Disposition: form-data; name=\"avatar\"; filename=\"photo.png\"",
            "Content-Type: image/png",
            "",
            "PNGDATA",
            "--TestBoundary123--",
            ""
        ].joined(separator: "\r\n")

        #expect(String(data: body, encoding: .utf8) == expected)
    }

    @Test("Default initializer generates a Boundary-prefixed boundary")
    func defaultBoundaryFormat() {
        let sut = MultipartDataEncoder()
        #expect(sut.boundary.hasPrefix("Boundary-"))
        #expect(sut.boundary.count > "Boundary-".count)
    }
}
