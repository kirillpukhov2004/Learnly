//
//  AuthTests.swift
//  LearnlyTests
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation
import Testing
@testable import Learnly

@Suite
struct AuthRepositoryTests {
    @Test("Signup saves tokens and returns mapped User")
    func signupSavesTokensAndReturnsUser() async throws {
        let publicClient = MockHTTPClient { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 201,
                httpVersion: nil,
                headerFields: nil
            )!

            return (AuthRepositoryTests.mockResponseData, response)
        }
        let authenticatedClient = MockHTTPClient { _ in
            Issue.record("Signup should use public client, not authenticatedClient")
            throw CancellationError()
        }
        let tokenStorage = InMemoryAuthTokenStorage()

        let sut = makeSUT(
            publicClient: publicClient,
            authenticatedClient: authenticatedClient,
            tokenStorage: tokenStorage
        )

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

        // 3. Verify request sent to publicClient
        let requests = await publicClient.receivedRequests
        #expect(requests.count == 1)
        #expect(requests.first?.url?.path == "/api/v1/auth/signup")
        #expect(requests.first?.httpMethod == "POST")
    }

    @Test("Failed login throws server error and does not save tokens")
    func loginFailureDoesNotSaveTokens() async throws {
        let tokenStorage = InMemoryAuthTokenStorage()
        let publicClient = MockHTTPClient { request in
            let response = HTTPURLResponse(
                url: request.url!, statusCode: 401, httpVersion: nil, headerFields: nil
            )!
            return (Self.mockErrorData, response)
        }
        let sut = makeSUT(publicClient: publicClient, tokenStorage: tokenStorage)

        await #expect(throws: APIClientError.server(statusCode: 401, reason: "Invalid email or password.")) {
            try await sut.logIn(email: "alice@learnly.test", password: "wrong")
        }
        #expect(await tokenStorage.tokens == nil)
    }

    @Test("Logout still clears local tokens even if server request fails")
    func logoutClearsTokensWhenServerFails() async throws {
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: Self.mockTokens)
        let authenticatedClient = MockHTTPClient { _ in
            throw HTTPClientError.noInternet
        }
        let sut = makeSUT(authenticatedClient: authenticatedClient, tokenStorage: tokenStorage)

        try await sut.logOut()

        #expect(await authenticatedClient.receivedRequests.count == 1)
        #expect(await tokenStorage.tokens == nil)
        #expect(await tokenStorage.clearCallCount == 1)
    }

    @Test("Refresh session saves new authentication tokens")
    func refreshSessionSavesNewTokens() async throws {
        let publicClient = MockHTTPClient { request in
            if let requestedPath = request.url?.path(),
               requestedPath == "/api/v1/auth/refresh" {
                let response = HTTPURLResponse(
                    url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil
                )!
                return (Self.mockResponseData, response)
            } else {
                let response = HTTPURLResponse(
                    url: request.url!, statusCode: 401, httpVersion: nil, headerFields: nil
                )!
                return (Self.mockErrorData, response)
            }
        }
        let authenticatedClient = MockHTTPClient { _ in
            Issue.record("Refresh should use public client, not authenticatedClient")
            throw CancellationError()
        }
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: Self.mockTokens)
        let sut = makeSUT(
            publicClient: publicClient,
            authenticatedClient: authenticatedClient,
            tokenStorage: tokenStorage
        )

        let user = try #require(await sut.restoreSession())

        #expect(user.name == "Alice")
        #expect(user.email == "alice@learnly.test")

        let requests = await publicClient.receivedRequests
        #expect(requests.count == 1)

        let request = try #require(requests.first)
        #expect(request.url?.path() == "/api/v1/auth/refresh")
        #expect(request.httpMethod == "POST")
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")

        let body = try #require(request.httpBody)
        let payload = try JSONDecoder().decode([String: String].self, from: body)
        #expect(payload == ["refreshToken": Self.mockTokens.refreshToken])

        let expectedTokens = AuthTokens(
            accessToken: "access-123",
            refreshToken: "refresh-456",
            expiresAt: "2026-12-01T13:00:00Z"
        )
        let savedTokens = try #require(await tokenStorage.tokens)
        #expect(savedTokens == expectedTokens)
    }

    @Test("Signup with empty name omits displayName from request body")
    func signupWithEmptyNameOmitsDisplayName() async throws {
        let publicClient = MockHTTPClient { request in
            let response = HTTPURLResponse(
                url: request.url!, statusCode: 201, httpVersion: nil, headerFields: nil
            )!
            return (Self.mockResponseData, response)
        }
        let tokenStorage = InMemoryAuthTokenStorage()
        let sut = makeSUT(publicClient: publicClient, tokenStorage: tokenStorage)

        _ = try await sut.signUp(email: "alice@learnly.test", password: "password123", name: "   ")

        let request = try #require(await publicClient.receivedRequests.first)
        let body = try #require(request.httpBody)
        let payload = try JSONDecoder().decode([String: String].self, from: body)
        #expect(payload["displayName"] == nil)
        #expect(payload["email"] == "alice@learnly.test")
    }

    @Test("Delete account sends authenticated DELETE and clears local tokens")
    func deleteAccountClearsLocalTokensOnSuccess() async throws {
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: Self.mockTokens)
        let authenticatedClient = MockHTTPClient { request in
            let response = HTTPURLResponse(
                url: request.url!, statusCode: 204, httpVersion: nil, headerFields: nil
            )!
            return (Data(), response)
        }
        let sut = makeSUT(authenticatedClient: authenticatedClient, tokenStorage: tokenStorage)

        try await sut.deleteAccount()

        let request = try #require(await authenticatedClient.receivedRequests.first)
        #expect(request.url?.path() == "/api/v1/auth/account")
        #expect(request.httpMethod == "DELETE")
        #expect(await tokenStorage.tokens == nil)
        #expect(await tokenStorage.clearCallCount == 1)
    }

    @Test("Delete account failure preserves local tokens and throws")
    func deleteAccountFailurePreservesLocalTokens() async throws {
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: Self.mockTokens)
        let authenticatedClient = MockHTTPClient { _ in
            throw HTTPClientError.noInternet
        }
        let sut = makeSUT(authenticatedClient: authenticatedClient, tokenStorage: tokenStorage)

        await #expect(throws: HTTPClientError.noInternet) {
            try await sut.deleteAccount()
        }
        #expect(await tokenStorage.tokens == Self.mockTokens)
        #expect(await tokenStorage.clearCallCount == 0)
    }
}

private extension AuthRepositoryTests {
    func makeSUT(
        publicClient: any HTTPClient = MockHTTPClient { _ in throw HTTPClientError.invalidURL },
        authenticatedClient: any HTTPClient = MockHTTPClient { _ in throw HTTPClientError.invalidURL },
        tokenStorage: any AuthTokenStorage = InMemoryAuthTokenStorage()
    ) -> AuthRepository {
        let apiClient = APIClient(
            baseURL: URL(string: "https://example.test/")!,
            publicClient: publicClient,
            authenticatedClient: authenticatedClient
        )
        return AuthRepository(apiClient: apiClient, tokenStorage: tokenStorage)
    }

    static let mockResponseData = Data("""
    {
      "accessToken": "access-123",
      "tokenType": "bearer",
      "expiresIn": 3600,
      "expiresAt": "2026-12-01T13:00:00Z",
      "refreshToken": "refresh-456",
      "user": {
        "id": "00000000-0000-4000-8000-000000000001",
        "email": "alice@learnly.test",
        "displayName": "Alice",
        "avatarUrl": null,
        "hasPassword": true,
        "githubLinked": false,
        "createdAt": "2026-12-01T12:00:00Z"
      }
    }
    """.utf8)

    static let mockErrorData = Data(#"{"error":true,"reason":"Invalid email or password."}"#.utf8)

    static let mockTokens = AuthTokens(accessToken: "a", refreshToken: "r", expiresAt: "2026-12-01T12:00:00Z")
}
