//
//  AuthenticatedHTTPClientTestHelpers.swift
//  AuthenticationTests
//
//  Created by Kirill Pukhov on 21.12.2026.
//

import Foundation

enum HTTPTestHelpers {
    static func makeResponse(url: URL?, statusCode: Int) -> HTTPURLResponse {
        HTTPURLResponse(
            url: url ?? URL(string: "https://example.test/")!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
    }
}

actor RefreshRecorder {
    private(set) var tokens: [String] = []

    func record(refreshToken: String) {
        tokens.append(refreshToken)
    }
}
