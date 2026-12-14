//
//  AuthenticatedHTTPClient.swift
//  AuthorizationInterface
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation
import AuthenticationInterface
import NetworkingInterface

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
