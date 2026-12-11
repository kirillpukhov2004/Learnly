//
//  MockHTTPClient.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation
import NetworkingInterface

public actor MockHTTPClient: HTTPClient {
    public private(set) var receivedRequests: [URLRequest] = []
    public private(set) var receivedUploadBodies: [Data] = []
    private let handler: @Sendable (URLRequest) async throws -> (Data, HTTPURLResponse)

    public init(handler: @Sendable @escaping (URLRequest) async throws -> (Data, HTTPURLResponse)) {
        self.handler = handler
    }

    public func data(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        receivedRequests.append(request)
        return try await handler(request)
    }

    public func upload(
        _ request: URLRequest,
        from bodyData: Data,
        onProgress: @escaping @Sendable (UploadProgress) -> Void
    ) async throws -> (Data, HTTPURLResponse) {
        receivedRequests.append(request)
        receivedUploadBodies.append(bodyData)
        return try await handler(request)
    }
}
