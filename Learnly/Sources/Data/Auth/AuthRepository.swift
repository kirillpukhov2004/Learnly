//
//  AuthRepository.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

public final class AuthRepository {
    private let apiClient: APIClient
    private let authTokenStorage: any AuthTokenStorage

    public init(apiClient: APIClient, authTokenStorage: any AuthTokenStorage) {
        self.apiClient = apiClient
        self.authTokenStorage = authTokenStorage
    }

    public func signUp(email: String, password: String, displayName: String) async throws -> User {
        let dto = SignUpRequestDTO(email: email, password: password, displayName: displayName)
        return try await authenticate(endpoint: .signup(dto))
    }

    public func logIn(email: String, password: String) async throws -> User {
        let dto = LoginRequestDTO(email: email, password: password)
        return try await authenticate(endpoint: .login(dto))
    }

    public func logOut() async throws {
        try? await apiClient.send(AuthEndpoint.logout)
        try await authTokenStorage.clear()
    }

    private func authenticate(endpoint: AuthEndpoint) async throws -> User {
        let response: AuthResponseDTO = try await apiClient.send(endpoint)
        let tokens = AuthTokens(
            accessToken: response.accessToken,
            refreshToken: response.refreshToken,
            expiresAt: response.expiresAt
        )
        try await authTokenStorage.save(tokens)
        return try response.user.toDomain()
    }
}
