//
//  JSONParameterEncoderTests.swift
//  NetworkingTests
//
//  Created by Kirill Pukhov on 18.12.2026.
//

import Foundation
import Testing
import Networking

@Suite
struct JSONParameterEncoderTests {
    @Test("Encodes parameters as JSON and sets application/json Content-Type")
    func encodesParametersAndSetsContentType() throws {
        let sut = JSONParameterEncoder()
        let url = try #require(URL(string: "https://example.test/api/v1/items"))
        var request = URLRequest(url: url)
        let payload = SamplePayload(userName: "Alice", itemCount: 3)

        try sut.encode(payload, into: &request)

        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
        let body = try #require(request.httpBody)
        let decoded = try JSONDecoder().decode(SamplePayload.self, from: body)
        #expect(decoded == payload)
    }

    @Test("Uses injected JSONEncoder configuration")
    func usesCustomJSONEncoder() throws {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        let sut = JSONParameterEncoder(jsonEncoder: encoder)
        let url = try #require(URL(string: "https://example.test/api/v1/items"))
        var request = URLRequest(url: url)

        try sut.encode(SamplePayload(userName: "Alice", itemCount: 3), into: &request)

        let body = try #require(request.httpBody)
        let jsonObject = try #require(try JSONSerialization.jsonObject(with: body) as? [String: Any])
        #expect(jsonObject["user_name"] as? String == "Alice")
        #expect(jsonObject["item_count"] as? Int == 3)
    }

    @Test("Propagates encoding errors without mutating request")
    func propagatesEncodingError() throws {
        let sut = JSONParameterEncoder()
        let url = try #require(URL(string: "https://example.test/api/v1/items"))
        var request = URLRequest(url: url)

        #expect(throws: EncodingError.self) {
            try sut.encode(UnencodablePayload(), into: &request)
        }
        #expect(request.httpBody == nil)
        #expect(request.value(forHTTPHeaderField: "Content-Type") == nil)
    }
}

// MARK: - Helpers

private struct SamplePayload: Codable, Equatable, Sendable {
    let userName: String
    let itemCount: Int
}

private struct UnencodablePayload: Encodable, Sendable {
    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(Double.nan)
    }
}
