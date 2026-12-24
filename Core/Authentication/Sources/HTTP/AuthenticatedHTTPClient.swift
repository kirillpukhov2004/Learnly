//
//  AuthenticatedHTTPClient.swift
//  AuthenticationInterface
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation
import AuthenticationInterface
import NetworkingInterface

public actor AuthenticatedHTTPClient: HTTPClient {
    private static let unrecoverableRefreshStatusCodes: Set<Int> = [400, 401, 403]

    private let decoratee: any HTTPClient
    private let tokenStorage: any AuthTokenStorage
    private let refreshTokens: @Sendable (String) async throws -> AuthTokens
    private let onSessionExpired: (@Sendable () -> Void)?

    private let now: @Sendable () -> Date
    private let refreshLeeway: TimeInterval

    private var refreshTask: Task<AuthTokens, any Error>?

    // MARK: - Lifecycle

    public init(
        decoratee: any HTTPClient,
        tokenStorage: KeychainAuthTokenStorage,
        refreshClient: any APIClient,
        onSessionExpired: @escaping @Sendable () -> Void
    ) {
        self.init(
            decoratee: decoratee,
            tokenStorage: tokenStorage as any AuthTokenStorage,
            refreshClient: refreshClient,
            onSessionExpired: onSessionExpired
        )
    }

    init(
        decoratee: any HTTPClient,
        tokenStorage: any AuthTokenStorage,
        refreshClient: any APIClient,
        refreshLeeway: TimeInterval = 60,
        now: @Sendable @escaping () -> Date = Date.init,
        onSessionExpired: @escaping @Sendable () -> Void
    ) {
        self.init(
            decoratee: decoratee,
            tokenStorage: tokenStorage,
            onSessionExpired: onSessionExpired,
            refreshLeeway: refreshLeeway,
            now: now
        ) { refreshToken in
            try await Self.refreshTokens(
                refreshToken: refreshToken,
                apiClient: refreshClient,
                now: now
            )
        }
    }

    init(
        decoratee: any HTTPClient,
        tokenStorage: any AuthTokenStorage,
        onSessionExpired: (@Sendable () -> Void)? = nil,
        refreshLeeway: TimeInterval = 60,
        now: @Sendable @escaping () -> Date = Date.init,
        refreshTokens: @Sendable @escaping (String) async throws -> AuthTokens
    ) {
        self.decoratee = decoratee
        self.tokenStorage = tokenStorage
        self.onSessionExpired = onSessionExpired
        self.refreshTokens = refreshTokens
        self.refreshLeeway = refreshLeeway
        self.now = now
    }

    // MARK: - Token Provider

    public func validAccessToken() async throws -> String {
        guard let storedTokens = try await tokenStorage.load() else {
            throw HTTPClientError.authenticationRequired
        }

        if shouldRefresh(storedTokens) {
            return try await refreshIfNeeded(staleTokens: storedTokens).accessToken
        }

        return storedTokens.accessToken
    }

    public func refreshAccessToken(afterUnauthorizedToken staleToken: String) async throws -> String {
        guard let currentTokens = try await tokenStorage.load() else {
            throw HTTPClientError.authenticationRequired
        }

        if currentTokens.accessToken != staleToken {
            return currentTokens.accessToken
        }

        return try await refreshIfNeeded(staleTokens: currentTokens).accessToken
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
        guard let storedTokens = try await tokenStorage.load() else {
            throw HTTPClientError.authenticationRequired
        }

        let activeTokens: AuthTokens
        if shouldRefresh(storedTokens) {
            do {
                activeTokens = try await refreshIfNeeded(staleTokens: storedTokens)
            } catch HTTPClientError.noInternet {
                activeTokens = storedTokens
            }
        } else {
            activeTokens = storedTokens
        }

        var authenticatedRequest = request
        authenticateRequest(&authenticatedRequest, accessToken: activeTokens.accessToken)

        let (data, response) = try await handler(authenticatedRequest)

        if response.statusCode == 401 {
            let newTokens = try await refreshIfNeeded(staleTokens: activeTokens)
            authenticateRequest(&authenticatedRequest, accessToken: newTokens.accessToken)
            onRetry?()
            return try await handler(authenticatedRequest)
        }

        return (data, response)
    }

    private func authenticateRequest(_ request: inout URLRequest, accessToken: String) {
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
    }

    private func shouldRefresh(_ tokens: AuthTokens) -> Bool {
        tokens.expiresAt.timeIntervalSince(now()) < refreshLeeway
    }

    private func refreshIfNeeded(staleTokens: AuthTokens) async throws -> AuthTokens {
        if let refreshTask {
            return try await refreshTask.value
        }

        let task = Task<AuthTokens, any Error> { [tokenStorage, refreshTokens, onSessionExpired] in
            guard let currentTokens = try await tokenStorage.load() else {
                throw HTTPClientError.authenticationRequired
            }
            guard currentTokens.accessToken == staleTokens.accessToken else {
                return currentTokens
            }

            do {
                let newTokens = try await refreshTokens(currentTokens.refreshToken)
                let didSave = try await tokenStorage.save(newTokens, ifCurrentEquals: currentTokens)
                guard didSave else {
                    throw HTTPClientError.authenticationRequired
                }
                return newTokens
            } catch HTTPClientError.authenticationRequired {
                let clearResult = try? await tokenStorage.clear(ifCurrentEquals: currentTokens)
                if clearResult != false {
                    onSessionExpired?()
                }
                throw HTTPClientError.authenticationRequired
            }
        }
        refreshTask = task
        defer { refreshTask = nil }
        return try await task.value
    }

    private static func refreshTokens(
        refreshToken: String,
        apiClient: any APIClient,
        now: @Sendable () -> Date
    ) async throws -> AuthTokens {
        let endpoint = AuthEndpoint.refresh(RefreshTokenRequestDTO(refreshToken: refreshToken))
        do {
            let dto: AuthResponseDTO = try await apiClient.data(endpoint)
            return dto.toAuthTokens(now: now())
        } catch APIClientError.server(statusCode: let statusCode, reason: _)
            where Self.unrecoverableRefreshStatusCodes.contains(statusCode) {
            throw HTTPClientError.authenticationRequired
        }
    }
}
