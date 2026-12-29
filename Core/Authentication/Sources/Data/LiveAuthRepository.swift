//
//  LiveAuthRepository.swift
//  Authorization
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import CoreModels
import NetworkingInterface
import AuthenticationInterface

public final class LiveAuthRepository: AuthRepository {
    private let apiClient: any APIClient
    private let tokenStorage: any AuthTokenStorage

    // MARK: - Lifecycle

    public convenience init(apiClient: any APIClient, tokenStorage: KeychainAuthTokenStorage) {
        self.init(apiClient: apiClient, tokenStorage: tokenStorage as any AuthTokenStorage)
    }

    init(apiClient: any APIClient, tokenStorage: any AuthTokenStorage) {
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
            if case APIClientError.server(statusCode: let statusCode, _) = error,
               [400, 401, 403].contains(statusCode) {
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

    public func forgotPassword(email: String) async throws {
        let dto = ForgotPasswordRequestDTO(email: email)
        try await apiClient.data(AuthEndpoint.forgotPassword(dto))
    }

    public func resetPassword(token: String, newPassword: String) async throws -> User {
        let dto = ResetPasswordRequestDTO(token: token, newPassword: newPassword)
        return try await authenticate(endpoint: AuthEndpoint.resetPassword(dto))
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
        let user = try response.user.toDomain(baseURL: apiClient.baseURL)
        let tokens = AuthTokens(
            accessToken: response.accessToken,
            refreshToken: response.refreshToken,
            expiresAt: response.expiresAt
        )
        try await tokenStorage.save(tokens)
        return user
    }
}
