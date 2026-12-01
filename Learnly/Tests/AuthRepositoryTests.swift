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
    @Test("Sign up saves tokens and returns mapped User")
    func signUpSavesTokensAndReturnsUser() async throws {
        let publicClient = MockHTTPClient { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 201,
                httpVersion: nil,
                headerFields: nil
            )!

            return (AuthRepositoryTests.authResponseJSON, response)
        }
        let authenticatedClient = MockHTTPClient { _ in
            Issue.record("Signup should use public client, not authenticatedClient")
            throw URLError(.cancelled)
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
            displayName: "Alice"
        )

        // 1. Verify User mapping
        #expect(user.email == "alice@learnly.test")
        #expect(user.displayName == "Alice")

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
        let errorJSON = Data(#"{"error":true,"reason":"Invalid email or password."}"#.utf8)
        let publicClient = MockHTTPClient { request in
            let response = HTTPURLResponse(
                url: request.url!, statusCode: 401, httpVersion: nil, headerFields: nil
            )!
            return (errorJSON, response)
        }
        let sut = makeSUT(publicClient: publicClient, tokenStorage: tokenStorage)

        await #expect(throws: APIClientError.server(statusCode: 401, reason: "Invalid email or password.")) {
            try await sut.logIn(email: "alice@learnly.test", password: "wrong")
        }
        #expect(await tokenStorage.tokens == nil)
    }

    @Test("Logout still clears local tokens even if server request fails")
    func logoutClearsTokensWhenServerFails() async throws {
        let existingTokens = AuthTokens(
            accessToken: "a", refreshToken: "r", expiresAt: "2026-12-01T12:00:00Z"
        )
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: existingTokens)
        let authenticatedClient = MockHTTPClient { _ in
            throw URLError(.notConnectedToInternet)
        }
        let sut = makeSUT(authenticatedClient: authenticatedClient, tokenStorage: tokenStorage)

        try await sut.logOut()

        #expect(await authenticatedClient.receivedRequests.count == 1)
        #expect(await tokenStorage.tokens == nil)
        #expect(await tokenStorage.clearCallCount == 1)
    }
}

private extension AuthRepositoryTests {
    func makeSUT(
        publicClient: any HTTPClient = MockHTTPClient { _ in throw URLError(.badURL) },
        authenticatedClient: any HTTPClient = MockHTTPClient { _ in throw URLError(.badURL) },
        tokenStorage: any AuthTokenStorage = InMemoryAuthTokenStorage()
    ) -> AuthRepository {
        let apiClient = APIClient(
            baseURL: URL(string: "https://example.test/")!,
            publicClient: publicClient,
            authenticatedClient: authenticatedClient
        )
        return AuthRepository(apiClient: apiClient, authTokenStorage: tokenStorage)
    }

    static let authResponseJSON = Data("""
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
}
