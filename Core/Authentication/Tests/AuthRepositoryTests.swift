//
//  AuthRepositoryTests.swift
//  AuthorizationTests
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation
import Testing
import Authentication
import AuthenticationInterface
import AuthenticationTesting
import NetworkingInterface
import NetworkingTesting

@Suite
struct AuthRepositoryTests {
    @Test("Signup saves tokens and returns mapped User")
    func signupSavesTokensAndReturnsUser() async throws {
        let apiClient = MockAPIClient { endpoint in
            guard endpoint.path == "api/v1/auth/signup" else {
                Issue.record("Unexpected endpoint path: \(endpoint.path)")
                throw CancellationError()
            }
            return AuthFixtures.authResponseData
        }
        let tokenStorage = InMemoryAuthTokenStorage()
        let sut = makeSUT(apiClient: apiClient, tokenStorage: tokenStorage)

        let user = try await sut.signUp(
            email: "alice@learnly.test",
            password: "password123",
            name: "Alice"
        )

        // 1. Verify User mapping
        #expect(user.email == "alice@learnly.test")
        #expect(user.name == "Alice")

        // 2. Verify tokens were saved
        let savedTokens = try #require(await tokenStorage.tokens)
        #expect(savedTokens.accessToken == "access-123")
        #expect(savedTokens.refreshToken == "refresh-456")

        // 3. Verify endpoint metadata
        let endpoints = await apiClient.receivedEndpoints
        #expect(endpoints.count == 1)
        let endpoint = try #require(endpoints.first)
        #expect(endpoint.path == "api/v1/auth/signup")
        #expect(endpoint.method == .post)
        #expect(endpoint.requiresAuth == false)
    }

    @Test("Failed login throws server error and does not save tokens")
    func loginFailureDoesNotSaveTokens() async throws {
        let tokenStorage = InMemoryAuthTokenStorage()
        let apiClient = MockAPIClient { _ in
            throw APIClientError.server(statusCode: 401, reason: "Invalid email or password.")
        }
        let sut = makeSUT(apiClient: apiClient, tokenStorage: tokenStorage)

        await #expect(throws: APIClientError.server(statusCode: 401, reason: "Invalid email or password.")) {
            try await sut.logIn(email: "alice@learnly.test", password: "wrong")
        }
        #expect(await tokenStorage.tokens == nil)
    }

    @Test("Logout still clears local tokens even if server request fails")
    func logoutClearsTokensWhenServerFails() async throws {
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: AuthFixtures.defaultAuthTokens)
        let apiClient = MockAPIClient { _ in
            throw HTTPClientError.noInternet
        }
        let sut = makeSUT(apiClient: apiClient, tokenStorage: tokenStorage)

        try await sut.logOut()

        let endpoints = await apiClient.receivedEndpoints
        #expect(endpoints.count == 1)
        let endpoint = try #require(endpoints.first)
        #expect(endpoint.path == "api/v1/auth/logout")
        #expect(endpoint.requiresAuth == true)
        #expect(await tokenStorage.tokens == nil)
        #expect(await tokenStorage.clearCallCount == 1)
    }

    @Test("Refresh session saves new authentication tokens")
    func refreshSessionSavesNewTokens() async throws {
        let apiClient = MockAPIClient { endpoint in
            if endpoint.path == "api/v1/auth/refresh" {
                return AuthFixtures.authResponseData
            }
            throw APIClientError.server(statusCode: 401, reason: "Invalid email or password.")
        }
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: AuthFixtures.defaultAuthTokens)
        let sut = makeSUT(apiClient: apiClient, tokenStorage: tokenStorage)

        let user = try #require(await sut.restoreSession())

        #expect(user.name == "Alice")
        #expect(user.email == "alice@learnly.test")

        let endpoints = await apiClient.receivedEndpoints
        #expect(endpoints.count == 1)

        let endpoint = try #require(endpoints.first)
        #expect(endpoint.path == "api/v1/auth/refresh")
        #expect(endpoint.method == .post)
        #expect(endpoint.requiresAuth == false)

        let payload = try decodeJSONBody(from: endpoint)
        #expect(payload == ["refreshToken": AuthFixtures.defaultAuthTokens.refreshToken])

        let savedTokens = try #require(await tokenStorage.tokens)
        #expect(savedTokens == AuthFixtures.authenticatedTokens)
    }

    @Test("Signup with empty name omits displayName from request body")
    func signupWithEmptyNameOmitsDisplayName() async throws {
        let apiClient = MockAPIClient { _ in AuthFixtures.authResponseData }
        let tokenStorage = InMemoryAuthTokenStorage()
        let sut = makeSUT(apiClient: apiClient, tokenStorage: tokenStorage)

        _ = try await sut.signUp(email: "alice@learnly.test", password: "password123", name: "   ")

        let endpoint = try #require(await apiClient.receivedEndpoints.first)
        let payload = try decodeJSONBody(from: endpoint)
        #expect(payload["displayName"] == nil)
        #expect(payload["email"] == "alice@learnly.test")
    }

    @Test("Delete account sends authenticated DELETE and clears local tokens")
    func deleteAccountClearsLocalTokensOnSuccess() async throws {
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: AuthFixtures.defaultAuthTokens)
        let apiClient = MockAPIClient { _ in Data() }
        let sut = makeSUT(apiClient: apiClient, tokenStorage: tokenStorage)

        try await sut.deleteAccount()

        let endpoint = try #require(await apiClient.receivedEndpoints.first)
        #expect(endpoint.path == "api/v1/auth/account")
        #expect(endpoint.method == .delete)
        #expect(endpoint.requiresAuth == true)
        #expect(await tokenStorage.tokens == nil)
        #expect(await tokenStorage.clearCallCount == 1)
    }

    @Test("Delete account failure preserves local tokens and throws")
    func deleteAccountFailurePreservesLocalTokens() async throws {
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: AuthFixtures.defaultAuthTokens)
        let apiClient = MockAPIClient { _ in
            throw HTTPClientError.noInternet
        }
        let sut = makeSUT(apiClient: apiClient, tokenStorage: tokenStorage)

        await #expect(throws: HTTPClientError.noInternet) {
            try await sut.deleteAccount()
        }
        #expect(await tokenStorage.tokens == AuthFixtures.defaultAuthTokens)
        #expect(await tokenStorage.clearCallCount == 0)
    }
}

private extension AuthRepositoryTests {
    func makeSUT(
        apiClient: any APIClient = MockAPIClient { _ in throw HTTPClientError.invalidURL },
        tokenStorage: any AuthTokenStorage = InMemoryAuthTokenStorage()
    ) -> LiveAuthRepository {
        LiveAuthRepository(apiClient: apiClient, tokenStorage: tokenStorage)
    }

    func decodeJSONBody(from endpoint: any Endpoint) throws -> [String: String] {
        guard case .json(let parameters, let encoder) = endpoint.body else {
            Issue.record("Expected JSON request body")
            throw CancellationError()
        }
        let data = try encoder.encode(parameters)
        return try JSONDecoder().decode([String: String].self, from: data)
    }
}
