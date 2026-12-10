//
//  MockHTTPClient.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation
@testable import Learnly

actor MockHTTPClient: HTTPClient {
    private(set) var receivedRequests: [URLRequest] = []
    private(set) var receivedUploadBodies: [Data] = []
    private let handler: @Sendable (URLRequest) async throws -> (Data, HTTPURLResponse)

    init(handler: @Sendable @escaping (URLRequest) async throws -> (Data, HTTPURLResponse)) {
        self.handler = handler
    }

    func data(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        receivedRequests.append(request)
        return try await handler(request)
    }

    func upload(
        _ request: URLRequest,
        from bodyData: Data,
        onProgress: @escaping @Sendable (Learnly.UploadProgress) -> Void
    ) async throws -> (Data, HTTPURLResponse) {
        receivedRequests.append(request)
        receivedUploadBodies.append(bodyData)
        return try await handler(request)
    }
}
