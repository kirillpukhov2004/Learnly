//
//  LiveAuthRepository.swift
//  Authorization
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation
import CoreModels
import NetworkingInterface
import AuthenticationInterface

public final class LiveAuthRepository: AuthRepository {
    private let apiClient: any APIClient
    private let tokenStorage: any AuthTokenStorage
    private let now: @Sendable () -> Date
    private let pkceGenerator: any PKCEGenerator
    private let webAuthSessionRunner: any WebAuthenticationSessionRunner

    // MARK: - Lifecycle

    public convenience init(
        apiClient: any APIClient,
        tokenStorage: KeychainAuthTokenStorage
    ) {
        self.init(apiClient: apiClient, tokenStorage: tokenStorage as any AuthTokenStorage)
    }

    init(
        apiClient: any APIClient,
        tokenStorage: any AuthTokenStorage,
        now: @Sendable @escaping () -> Date = Date.init,
        pkceGenerator: any PKCEGenerator = CryptoPKCEGenerator(),
        webAuthSessionRunner: any WebAuthenticationSessionRunner = LiveWebAuthenticationSessionRunner(
            prefersEphemeralWebBrowserSession: false
        )
    ) {
        self.apiClient = apiClient
        self.tokenStorage = tokenStorage
        self.now = now
        self.pkceGenerator = pkceGenerator
        self.webAuthSessionRunner = webAuthSessionRunner
    }

    // MARK: - Session

    public func restoreSession() async throws -> User? {
        do {
            guard let tokens = try await tokenStorage.load() else { return nil }

            let dto = RefreshTokenRequestDTO(refreshToken: tokens.refreshToken)
            return try await authenticate(endpoint: .refresh(dto))
        } catch let error as DecodingError {
            try? await clearSession()

            throw error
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

    public func logInWithGitHub() async throws -> User {
        let pkcePair = try pkceGenerator.generate()
        let urlBuilder = GitHubOAuthURLBuilder()
        let url = urlBuilder.makeAuthorizeURL(baseURL: apiClient.baseURL, codeChallenge: pkcePair.codeChallenge)
        let callbackURL = try await webAuthSessionRunner.authenticate(
            url: url,
            callbackURLScheme: GitHubOAuthURLBuilder.callbackURLScheme
        )
        let code = try urlBuilder.extractAuthorizationCode(from: callbackURL)
        let dto = GitHubTokenRequestDTO(code: code, codeVerifier: pkcePair.codeVerifier)
        return try await authenticate(endpoint: .githubToken(dto))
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
        let authTokens = response.toAuthTokens(now: now())
        try await tokenStorage.save(authTokens)
        return user
    }
}
