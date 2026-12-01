//
//  InMemoryAuthTokenStorage.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation
@testable import Learnly

actor InMemoryAuthTokenStorage: AuthTokenStorage {
    private(set) var tokens: AuthTokens?
    private(set) var clearCallCount: Int = 0

    init(initialTokens: AuthTokens? = nil) {
        self.tokens = initialTokens
    }

    func load() async throws -> AuthTokens? { tokens }

    func save(_ tokens: AuthTokens) async throws { self.tokens = tokens }

    func clear() async throws {
        clearCallCount += 1
        tokens = nil
    }
}
