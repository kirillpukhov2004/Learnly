//
//  AuthRepository.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

// MARK: - Protocol

public protocol AuthRepositoring: Sendable {
    func restoreSession() async throws -> User?
    func signUp(email: String, password: String, name: String?) async throws -> User
    func logIn(email: String, password: String) async throws -> User
    func logOut() async throws
    func deleteAccount() async throws
    func clearSession() async throws
}

// MARK: - AuthRepository

public final class AuthRepository: AuthRepositoring {
    private let apiClient: any APIClientProtocol
    private let tokenStorage: any AuthTokenStorage

    // MARK: - Lifecycle

    public init(apiClient: any APIClientProtocol, tokenStorage: any AuthTokenStorage) {
        self.apiClient = apiClient
        self.tokenStorage = tokenStorage
    }

    // MARK: - Session

    public func restoreSession() async throws -> User? {
        guard let tokens = try await tokenStorage.load() else { return nil }

        do {
            let dto = RefreshTokenRequestDTO(refreshToken: tokens.refreshToken)
            return try await authenticate(endpoint: .refresh(dto))
        } catch {
            if case APIClientError.server(statusCode: 401, _) = error {
                try? await clearSession()
            }

            throw error
        }
    }

    public func signUp(email: String, password: String, name: String?) async throws -> User {
        let trimmedName = name?.trimmingCharacters(in: .whitespacesAndNewlines)
        let displayName = trimmedName.flatMap { $0.isEmpty ? nil : $0 }
        let dto = SignUpRequestDTO(email: email, password: password, displayName: displayName)
        return try await authenticate(endpoint: .signup(dto))
    }

    public func logIn(email: String, password: String) async throws -> User {
        let dto = LoginRequestDTO(email: email, password: password)
        return try await authenticate(endpoint: .login(dto))
    }

    // MARK: - Account Management

    public func logOut() async throws {
        try? await apiClient.data(AuthEndpoint.logout)
        try await clearSession()
    }

    public func deleteAccount() async throws {
        try await apiClient.data(AuthEndpoint.deleteAccount)
        try await clearSession()
    }

    public func clearSession() async throws {
        try await tokenStorage.clear()
    }

    // MARK: - Private Helpers

    private func authenticate(endpoint: AuthEndpoint) async throws -> User {
        let response: AuthResponseDTO = try await apiClient.data(endpoint)
        let tokens = AuthTokens(
            accessToken: response.accessToken,
            refreshToken: response.refreshToken,
            expiresAt: response.expiresAt
        )
        try await tokenStorage.save(tokens)
        return try response.user.toDomain(baseURL: apiClient.baseURL)
    }
}
