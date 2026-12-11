//
//  AuthTokenStorage.swift
//  Authorization
//
//  Created by Kirill Pukhov on 11.12.2026.
//

public protocol AuthTokenStorage: Sendable {
    func load() async throws -> AuthTokens?
    func save(_ tokens: AuthTokens) async throws
    func clear() async throws
}
