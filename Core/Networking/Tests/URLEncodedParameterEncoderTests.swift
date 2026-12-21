//
//  URLEncodedParameterEncoderTests.swift
//  NetworkingTests
//
//  Created by Kirill Pukhov on 18.12.2026.
//

import Foundation
import Testing
import Networking
import NetworkingInterface

@Suite
struct URLEncodedParameterEncoderTests {
    @Test("Query string destination encodes RFC 3986 characters and handles nil values")
    func queryStringEncodesItemsIntoURL() throws {
        let sut = URLEncodedFormParameterEncoder(destination: .queryString)
        let url = try #require(URL(string: "https://example.test/search"))
        var request = URLRequest(url: url)
        let items = [
            URLQueryItem(name: "q", value: "swift 6+async/await & actors"),
            URLQueryItem(name: "safe-._~", value: "ok-._~"),
            URLQueryItem(name: "flag", value: nil)
        ]

        try sut.encode(items, into: &request)

        #expect(
            request.url?.absoluteString
                == "https://example.test/search?q=swift%206%2Basync%2Fawait%20%26%20actors&safe-._~=ok-._~&flag"
        )
        #expect(request.httpBody == nil)
    }

    @Test("Query string destination appends to existing query parameters")
    func queryStringAppendsToExistingQuery() throws {
        let sut = URLEncodedFormParameterEncoder(destination: .queryString)
        let url = try #require(URL(string: "https://example.test/search?page=1"))
        var request = URLRequest(url: url)

        try sut.encode([URLQueryItem(name: "limit", value: "20")], into: &request)

        #expect(request.url?.absoluteString == "https://example.test/search?page=1&limit=20")
    }

    @Test("Query string destination throws invalidURL when request URL is nil")
    func queryStringThrowsWhenURLIsNil() throws {
        let sut = URLEncodedFormParameterEncoder(destination: .queryString)
        let url = try #require(URL(string: "https://example.test/search"))
        var request = URLRequest(url: url)
        request.url = nil

        #expect(throws: HTTPClientError.invalidURL) {
            try sut.encode([URLQueryItem(name: "a", value: "b")], into: &request)
        }
    }

    @Test("HTTP body destination encodes form data and sets Content-Type header")
    func httpBodyEncodesFormAndSetsContentType() throws {
        let sut = URLEncodedFormParameterEncoder(destination: .httpBody)
        let url = try #require(URL(string: "https://example.test/login"))
        var request = URLRequest(url: url)

        try sut.encode(
            [
                URLQueryItem(name: "email", value: "alice+test@example.com"),
                URLQueryItem(name: "remember", value: nil)
            ],
            into: &request
        )

        #expect(request.url == url)
        #expect(
            request.value(forHTTPHeaderField: "Content-Type")
                == "application/x-www-form-urlencoded; charset=utf-8"
        )
        let body = try #require(request.httpBody)
        #expect(String(data: body, encoding: .utf8) == "email=alice%2Btest%40example.com&remember")
    }
}
