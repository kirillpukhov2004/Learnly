//
//  URLSessionHTTPClient.swift
//  Networking
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation
import NetworkingInterface

public final class URLSessionHTTPClient: HTTPClient {
    private let session: URLSession

    // MARK: - Lifecycle

    public init(session: URLSession = .shared) {
        self.session = session
    }

    // MARK: - HTTPClient

    public func data(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        try await execute {
            try await session.data(for: request)
        }
    }

    public func upload(
        _ request: URLRequest,
        from bodyData: Data,
        onProgress: @escaping @Sendable (UploadProgress) -> Void
    ) async throws -> (Data, HTTPURLResponse) {
        let delegate = UploadProgressDelegate(onProgress: onProgress)
        return try await execute {
            try await session.upload(for: request, from: bodyData, delegate: delegate)
        }
    }

    // MARK: - Helpers

    private func execute(
        _ handler: () async throws -> (Data, URLResponse)
    ) async throws -> (Data, HTTPURLResponse) {
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await handler()
        } catch {
            throw mapError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw HTTPClientError.invalidResponse
        }
        return (data, httpResponse)
    }

    private func mapError(_ error: any Error) -> any Error {
        guard let urlError = error as? URLError else { return error }

        switch urlError.code {
        case .cancelled:
            return CancellationError()
        case .notConnectedToInternet, .networkConnectionLost:
            return HTTPClientError.noInternet
        case .timedOut:
            return HTTPClientError.timeout
        case .badURL, .unsupportedURL:
            return HTTPClientError.invalidURL
        case .badServerResponse, .cannotParseResponse:
            return HTTPClientError.invalidResponse
        case .userAuthenticationRequired:
            return HTTPClientError.authenticationRequired
        default:
            return HTTPClientError.network(urlError.localizedDescription)
        }
    }
}
