//
//  HTTPClient.swift
//  Core
//
//  Created by Kirill Pukhov on 30.11.2026.
//

import Foundation

public protocol HTTPClient: Sendable {
    func perform(_ request: URLRequest) async throws -> (Data, HTTPURLResponse)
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
}

public actor AuthenticatedHTTPClient: HTTPClient {
    private let decoratee: any HTTPClient
    private let tokenStorage: any AuthTokenStorage
    private let refreshTokens: @Sendable (String) async throws -> AuthTokens

    private var refreshTask: Task<AuthTokens, any Error>?

    public init(
        dicoratee: any HTTPClient,
        tokenStorage: any AuthTokenStorage,
        refreshTokens: @Sendable @escaping (String) async throws -> AuthTokens
    ) {
        self.decoratee = dicoratee
        self.tokenStorage = tokenStorage
        self.refreshTokens = refreshTokens
    }

    public func perform(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        guard let tokens = try await tokenStorage.load() else {
            throw URLError(.userAuthenticationRequired)
        }

        var authenticatedRequest = request
        authenticatedRequest.setValue("Bearer \(tokens.accessToken)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await decoratee.perform(authenticatedRequest)

        if response.statusCode == 401 {
            let newTokens = try await refreshIfNeeded(failedTokens: tokens)
            try await tokenStorage.save(newTokens)
            authenticatedRequest.setValue("Bearer \(newTokens.accessToken)", forHTTPHeaderField: "Authorization")
            return try await decoratee.perform(authenticatedRequest)
        }

        return (data, response)
    }

    private func refreshIfNeeded(failedTokens: AuthTokens) async throws -> AuthTokens {
        guard let currentTokens = try await tokenStorage.load() else { return failedTokens }

        guard currentTokens.accessToken == failedTokens.accessToken else { return currentTokens }

        if let refreshTask { return try await refreshTask.value }

        let task = Task { try await refreshTokens(currentTokens.refreshToken) }
        refreshTask = task
        defer { refreshTask = nil }
        return try await task.value
    }
}
