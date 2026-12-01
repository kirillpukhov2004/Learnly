//
//  TokenRefresher.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

public actor TokenRefresher {
    private let tokenStorage: any AuthTokenStorage

    public init(tokenStorage: any AuthTokenStorage, activeTask: Task<AuthTokens, any Error>? = nil) {
        self.tokenStorage = tokenStorage
        self.activeTask = activeTask
    }

    private var activeTask: Task<AuthTokens, any Error>?

    public func refreshIfNeeded(
        failedAccessToken: String?,
        performRefresh: @escaping @Sendable () async throws -> AuthTokens
    ) async throws -> AuthTokens {
        if let activeTask {
            return try await activeTask.value
        }

        if let current = try await tokenStorage.load(), current.accessToken != failedAccessToken {
            return current
        }

        let task = Task { try await performRefresh() }
        activeTask = task
        defer { activeTask = nil }
        return try await task.value
    }
}
