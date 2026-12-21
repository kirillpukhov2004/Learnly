//
//  InMemoryAuthTokenStorage.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

@testable import Authentication

actor InMemoryAuthTokenStorage: AuthTokenStorage {
    private(set) var tokens: AuthTokens?
    private(set) var clearCallCount: Int = 0

    init(initialTokens: AuthTokens? = nil) {
        self.tokens = initialTokens
    }

    func load() async throws -> AuthTokens? { tokens }

    func save(_ tokens: AuthTokens) async throws { self.tokens = tokens }

    func save(_ tokens: AuthTokens, ifCurrentEquals expected: AuthTokens) async throws -> Bool {
        guard self.tokens == expected else { return false }
        self.tokens = tokens
        return true
    }

    func clear() async throws {
        clearCallCount += 1
        tokens = nil
    }

    func clear(ifCurrentEquals expected: AuthTokens) async throws -> Bool {
        guard tokens == expected else { return false }
        clearCallCount += 1
        tokens = nil
        return true
    }
}
