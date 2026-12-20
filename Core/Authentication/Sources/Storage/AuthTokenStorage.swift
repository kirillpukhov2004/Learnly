//
//  AuthTokenStorage.swift
//  Authorization
//
//  Created by Kirill Pukhov on 11.12.2026.
//

protocol AuthTokenStorage: Sendable {
    func load() async throws -> AuthTokens?
    func save(_ tokens: AuthTokens) async throws
    func save(_ tokens: AuthTokens, ifCurrentEquals expected: AuthTokens) async throws -> Bool
    func clear() async throws
    func clear(ifCurrentEquals expected: AuthTokens) async throws -> Bool
}
