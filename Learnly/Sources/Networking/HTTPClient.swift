//
//  HTTPClient.swift
//  Core
//
//  Created by Kirill Pukhov on 30.11.2026.
//

import Foundation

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

public protocol HTTPClient: Sendable {
    func perform(_ request: URLRequest) async throws -> (Data, HTTPURLResponse)
    func upload(
        _ request: URLRequest,
        from bodyData: Data,
        onProgress: @escaping @Sendable (UploadProgress) -> Void
    ) async throws -> (Data, HTTPURLResponse)
}

public final class URLSessionHTTPClient: HTTPClient {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    public func perform(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        return (data, httpResponse)
    }

    public func upload(
        _ request: URLRequest,
        from bodyData: Data,
        onProgress: @escaping @Sendable (UploadProgress) -> Void
    ) async throws -> (Data, HTTPURLResponse) {
        let delegate = UploadProgressDelegate(onProgress: onProgress)
        let (data, response) = try await session.upload(for: request, from: bodyData, delegate: delegate)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        return (data, httpResponse)
    }
}

public actor AuthenticatedHTTPClient: HTTPClient {
    private let decoratee: any HTTPClient
    private let tokenStorage: any AuthTokenStorage
    private let refreshTokens: @Sendable (String) async throws -> AuthTokens

    private var refreshTask: Task<AuthTokens, any Error>?

    public init(
        decoratee: any HTTPClient,
        tokenStorage: any AuthTokenStorage,
        refreshTokens: @Sendable @escaping (String) async throws -> AuthTokens
    ) {
        self.decoratee = decoratee
        self.tokenStorage = tokenStorage
        self.refreshTokens = refreshTokens
    }

    public func perform(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        try await executeWithAuth(request) { [decoratee] authenticatedRequest in
            try await decoratee.perform(authenticatedRequest)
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

    private func executeWithAuth(
        _ request: URLRequest,
        onRetry: (() -> Void)? = nil,
        handler: (URLRequest) async throws -> (Data, HTTPURLResponse)
    ) async throws -> (Data, HTTPURLResponse) {
        guard let tokens = try await tokenStorage.load() else { throw URLError(.userAuthenticationRequired) }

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
        guard let currentTokens = try await tokenStorage.load() else { throw URLError(.userAuthenticationRequired) }

        guard currentTokens.accessToken == failedTokens.accessToken else { return currentTokens }

        if let refreshTask { return try await refreshTask.value }

        let task = Task {
            let newTokens = try await refreshTokens(currentTokens.refreshToken)
            try await tokenStorage.save(newTokens)
            return newTokens
        }
        refreshTask = task
        defer { refreshTask = nil }
        return try await task.value
    }
}
