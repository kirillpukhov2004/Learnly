//
//  InMemoryAuthTokenStorage.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import AuthenticationInterface

public actor InMemoryAuthTokenStorage: AuthTokenStorage {
    public private(set) var tokens: AuthTokens?
    public private(set) var clearCallCount: Int = 0

    public init(initialTokens: AuthTokens? = nil) {
        self.tokens = initialTokens
    }

    public func load() async throws -> AuthTokens? { tokens }

    public func save(_ tokens: AuthTokens) async throws { self.tokens = tokens }

    public func clear() async throws {
        clearCallCount += 1
        tokens = nil
    }
}
