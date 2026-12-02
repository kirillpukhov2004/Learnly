//
//  AuthRepository.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

public final class AuthRepository: Sendable {
    private let apiClient: APIClient
    private let tokenStorage: any AuthTokenStorage

    public init(apiClient: APIClient, authTokenStorage: any AuthTokenStorage) {
        self.apiClient = apiClient
        self.tokenStorage = authTokenStorage
    }

    public func restoreSession() async throws -> User? {
        guard let tokens = try await tokenStorage.load() else { return nil }

        let dto = RefreshTokenRequestDTO(refreshToken: tokens.refreshToken)
        return try await authenticate(endpoint: .refresh(dto))
    }

    public func signUp(email: String, password: String, name: String) async throws -> User {
        let dto = SignUpRequestDTO(email: email, password: password, displayName: name)
        return try await authenticate(endpoint: .signup(dto))
    }

    public func logIn(email: String, password: String) async throws -> User {
        let dto = LoginRequestDTO(email: email, password: password)
        return try await authenticate(endpoint: .login(dto))
    }

    public func logOut() async throws {
        try? await apiClient.send(AuthEndpoint.logout)
        try await clearLocalSession()
    }

    public func clearLocalSession() async throws {
        try await tokenStorage.clear()
    }

    private func authenticate(endpoint: AuthEndpoint) async throws -> User {
        let response: AuthResponseDTO = try await apiClient.send(endpoint)
        let tokens = AuthTokens(
            accessToken: response.accessToken,
            refreshToken: response.refreshToken,
            expiresAt: response.expiresAt
        )
        try await tokenStorage.save(tokens)
        return try response.user.toDomain()
    }
}
