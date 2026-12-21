//
//  MockAPIClient.swift
//  NetworkingTesting
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation
import NetworkingInterface

public actor MockAPIClient: APIClient {
    public nonisolated let baseURL: URL
    public private(set) var receivedEndpoints: [any Endpoint] = []
    private let handler: @Sendable (any Endpoint) async throws -> Data
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    public init(
        baseURL: URL = URL(string: "https://example.test/")!,
        handler: @Sendable @escaping (any Endpoint) async throws -> Data
    ) {
        self.baseURL = baseURL
        self.handler = handler
    }

    public func data<Response: Decodable & Sendable>(_ endpoint: any Endpoint) async throws -> Response {
        receivedEndpoints.append(endpoint)
        let data = try await handler(endpoint)
        return try decoder.decode(Response.self, from: data)
    }

    public func data(_ endpoint: any Endpoint) async throws {
        receivedEndpoints.append(endpoint)
        _ = try await handler(endpoint)
    }

    public nonisolated func upload<Response: Decodable & Sendable>(_ endpoint: any Endpoint) -> UploadTask<Response> {
        UploadTask(
            progress: AsyncStream { $0.finish() },
            task: Task { throw CancellationError() }
        )
    }

    public nonisolated func upload(_ endpoint: any Endpoint) -> UploadTask<Void> {
        UploadTask(
            progress: AsyncStream { $0.finish() },
            task: Task { throw CancellationError() }
        )
    }
}
