//
//  HTTPClient.swift
//  Core
//
//  Created by Kirill Pukhov on 30.11.2026.
//

import Foundation

// MARK: - HTTPClientError

public enum HTTPClientError: LocalizedError, Equatable, Sendable {
    case invalidURL
    case invalidResponse
    case authenticationRequired
    case noInternet
    case timeout
    case network(String)

    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL is invalid."
        case .invalidResponse:
            return "Received an invalid response from the server."
        case .authenticationRequired:
            return "Your session has expired."
        case .noInternet:
            return "No internet connection."
        case .timeout:
            return "The request timed out."
        case .network(let message):
            let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? "A network error occurred." : trimmed
        }
    }
}

// MARK: - HTTPClient

public protocol HTTPClient: Sendable {
    func data(_ request: URLRequest) async throws -> (Data, HTTPURLResponse)
    func upload(
        _ request: URLRequest,
        from bodyData: Data,
        onProgress: @escaping @Sendable (UploadProgress) -> Void
    ) async throws -> (Data, HTTPURLResponse)
}

// MARK: - URLSessionHTTPClient

public final class URLSessionHTTPClient: HTTPClient {
    private let session: URLSession

    // MARK: - Lifecycle

    init(session: URLSession = .shared) {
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

// MARK: - AuthenticatedHTTPClient

public actor AuthenticatedHTTPClient: HTTPClient {
    private let decoratee: any HTTPClient
    private let tokenStorage: any AuthTokenStorage
    private let refreshTokens: @Sendable (String) async throws -> AuthTokens

    private var refreshTask: Task<AuthTokens, any Error>?

    // MARK: - Lifecycle

    public init(
        decoratee: any HTTPClient,
        tokenStorage: any AuthTokenStorage,
        refreshTokens: @Sendable @escaping (String) async throws -> AuthTokens
    ) {
        self.decoratee = decoratee
        self.tokenStorage = tokenStorage
        self.refreshTokens = refreshTokens
    }

    // MARK: - HTTPClient

    public func data(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        try await executeWithAuth(request) { [decoratee] authenticatedRequest in
            try await decoratee.data(authenticatedRequest)
        }
    }

    public func upload(
        _ request: URLRequest,
        from bodyData: Data,
        onProgress: @escaping @Sendable (UploadProgress) -> Void
    ) async throws -> (Data, HTTPURLResponse) {
        try await executeWithAuth(
            request,
            onRetry: {
                onProgress(UploadProgress(bytesSent: 0, totalBytesExpected: Int64(bodyData.count)))
            },
            handler: { [decoratee] authenticatedRequest in
                try await decoratee.upload(authenticatedRequest, from: bodyData, onProgress: onProgress)
            }
        )
    }

    // MARK: - Authentication & Refresh

    private func executeWithAuth(
        _ request: URLRequest,
        onRetry: (() -> Void)? = nil,
        handler: (URLRequest) async throws -> (Data, HTTPURLResponse)
    ) async throws -> (Data, HTTPURLResponse) {
        guard let tokens = try await tokenStorage.load() else { throw HTTPClientError.authenticationRequired }

        var authenticatedRequest = request
        authenticateRequest(&authenticatedRequest, accessToken: tokens.accessToken)

        let (data, response) = try await handler(authenticatedRequest)

        if response.statusCode == 401 {
            let newTokens = try await refreshIfNeeded(failedTokens: tokens)
            authenticateRequest(&authenticatedRequest, accessToken: newTokens.accessToken)
            onRetry?()
            return try await handler(authenticatedRequest)
        }

        return (data, response)
    }

    private func authenticateRequest(_ request: inout URLRequest, accessToken: String) {
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
    }

    private func refreshIfNeeded(failedTokens: AuthTokens) async throws -> AuthTokens {
        if let refreshTask {
            return try await refreshTask.value
        }

        let task = Task<AuthTokens, any Error> { [tokenStorage, refreshTokens] in
            guard let currentTokens = try await tokenStorage.load() else {
                throw HTTPClientError.authenticationRequired
            }
            guard currentTokens.accessToken == failedTokens.accessToken else {
                return currentTokens
            }
            let newTokens = try await refreshTokens(currentTokens.refreshToken)
            try await tokenStorage.save(newTokens)
            return newTokens
        }
        refreshTask = task
        defer { refreshTask = nil }
        return try await task.value
    }
}

// MARK: - UploadProgressDelegate

private final class UploadProgressDelegate: NSObject, URLSessionTaskDelegate, Sendable {
    private let onProgress: @Sendable (UploadProgress) -> Void

    init(onProgress: @escaping @Sendable (UploadProgress) -> Void) {
        self.onProgress = onProgress
    }

    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        didSendBodyData bytesSent: Int64,
        totalBytesSent: Int64,
        totalBytesExpectedToSend: Int64
    ) {
        onProgress(UploadProgress(bytesSent: totalBytesSent, totalBytesExpected: totalBytesExpectedToSend))
    }
}
