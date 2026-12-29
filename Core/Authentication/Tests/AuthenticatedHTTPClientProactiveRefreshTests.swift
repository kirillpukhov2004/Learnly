//
//  AuthenticatedHTTPClientProactiveRefreshTests.swift
//  AuthenticationTests
//
//  Created by Kirill Pukhov on 21.12.2026.
//

import Foundation
import Testing
@testable import Authentication
import NetworkingInterface
import NetworkingTesting

@Suite
struct ProactiveTokenRefreshTests {
    private let baseDate = Date(timeIntervalSince1970: 1_700_000_000)

    @Test("Expired token triggers a single proactive refresh before sending request")
    func proactivelyRefreshesExpiredTokenBeforeSendingRequest() async throws {
        let initialTokens = AuthFixtures.authTokens(
            accessToken: "expired-access",
            refreshToken: "old-refresh",
            expiresAt: baseDate.addingTimeInterval(-10)
        )
        let refreshedTokens = AuthFixtures.authTokens(
            accessToken: "fresh-access",
            refreshToken: "fresh-refresh",
            expiresAt: baseDate.addingTimeInterval(3600)
        )
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: initialTokens)
        let refreshRecorder = RefreshRecorder()

        let decoratee = MockHTTPClient { request in
            if request.value(forHTTPHeaderField: "Authorization") == "Bearer fresh-access" {
                return (Data("ok".utf8), HTTPTestHelpers.makeResponse(url: request.url, statusCode: 200))
            }
            return (Data(), HTTPTestHelpers.makeResponse(url: request.url, statusCode: 401))
        }

        let sut = AuthenticatedHTTPClient(
            decoratee: decoratee,
            tokenStorage: tokenStorage,
            now: { baseDate },
            refreshTokens: { refreshToken in
                await refreshRecorder.record(refreshToken: refreshToken)
                return refreshedTokens
            }
        )

        let url = try #require(URL(string: "https://example.test/api/v1/me"))
        let (data, response) = try await sut.data(URLRequest(url: url))

        #expect(response.statusCode == 200)
        #expect(String(data: data, encoding: .utf8) == "ok")
        #expect(await refreshRecorder.tokens == ["old-refresh"])
        let requests = await decoratee.receivedRequests
        #expect(requests.count == 1)
        #expect(requests.first?.value(forHTTPHeaderField: "Authorization") == "Bearer fresh-access")
        #expect(await tokenStorage.tokens == refreshedTokens)
    }

    @Test("Token expiring within 60 seconds triggers proactive refresh")
    func proactivelyRefreshesTokenWithinLeeway() async throws {
        let initialTokens = AuthFixtures.authTokens(
            accessToken: "expiring-access",
            refreshToken: "old-refresh",
            expiresAt: baseDate.addingTimeInterval(30)
        )
        let refreshedTokens = AuthFixtures.authTokens(
            accessToken: "fresh-access",
            refreshToken: "fresh-refresh",
            expiresAt: baseDate.addingTimeInterval(3600)
        )
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: initialTokens)
        let refreshRecorder = RefreshRecorder()

        let decoratee = MockHTTPClient { request in
            if request.value(forHTTPHeaderField: "Authorization") == "Bearer fresh-access" {
                return (Data("ok".utf8), HTTPTestHelpers.makeResponse(url: request.url, statusCode: 200))
            }
            return (Data(), HTTPTestHelpers.makeResponse(url: request.url, statusCode: 401))
        }

        let sut = AuthenticatedHTTPClient(
            decoratee: decoratee,
            tokenStorage: tokenStorage,
            now: { baseDate },
            refreshTokens: { refreshToken in
                await refreshRecorder.record(refreshToken: refreshToken)
                return refreshedTokens
            }
        )

        let url = try #require(URL(string: "https://example.test/api/v1/me"))
        let (_, response) = try await sut.data(URLRequest(url: url))

        #expect(response.statusCode == 200)
        #expect(await refreshRecorder.tokens == ["old-refresh"])
        let requests = await decoratee.receivedRequests
        #expect(requests.count == 1)
        #expect(requests.first?.value(forHTTPHeaderField: "Authorization") == "Bearer fresh-access")
    }

    @Test("Token with at least 60 seconds remaining does not trigger proactive refresh")
    func doesNotRefreshTokenOutsideLeeway() async throws {
        let initialTokens = AuthFixtures.authTokens(
            accessToken: "valid-access",
            refreshToken: "refresh",
            expiresAt: baseDate.addingTimeInterval(60)
        )
        let refreshedTokens = AuthFixtures.authTokens(
            accessToken: "fresh-access",
            refreshToken: "fresh-refresh",
            expiresAt: baseDate.addingTimeInterval(3600)
        )
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: initialTokens)
        let refreshRecorder = RefreshRecorder()

        let decoratee = MockHTTPClient { request in
            if request.value(forHTTPHeaderField: "Authorization") == "Bearer valid-access" {
                return (Data("ok".utf8), HTTPTestHelpers.makeResponse(url: request.url, statusCode: 200))
            }
            return (Data(), HTTPTestHelpers.makeResponse(url: request.url, statusCode: 401))
        }

        let sut = AuthenticatedHTTPClient(
            decoratee: decoratee,
            tokenStorage: tokenStorage,
            now: { baseDate },
            refreshTokens: { refreshToken in
                await refreshRecorder.record(refreshToken: refreshToken)
                return refreshedTokens
            }
        )

        let url = try #require(URL(string: "https://example.test/api/v1/me"))
        let (_, response) = try await sut.data(URLRequest(url: url))

        #expect(response.statusCode == 200)
        #expect(await refreshRecorder.tokens.isEmpty)
        let requests = await decoratee.receivedRequests
        #expect(requests.count == 1)
        #expect(requests.first?.value(forHTTPHeaderField: "Authorization") == "Bearer valid-access")
    }

    @Test("Concurrent requests with expired token share a single proactive refresh")
    func concurrentProactiveRefreshesShareSingleRefresh() async throws {
        let initialTokens = AuthFixtures.authTokens(
            accessToken: "expired-access",
            refreshToken: "old-refresh",
            expiresAt: baseDate.addingTimeInterval(-10)
        )
        let refreshedTokens = AuthFixtures.authTokens(
            accessToken: "fresh-access",
            refreshToken: "fresh-refresh",
            expiresAt: baseDate.addingTimeInterval(3600)
        )
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: initialTokens)
        let refreshRecorder = RefreshRecorder()

        let decoratee = MockHTTPClient { request in
            if request.value(forHTTPHeaderField: "Authorization") == "Bearer fresh-access" {
                return (Data("ok".utf8), HTTPTestHelpers.makeResponse(url: request.url, statusCode: 200))
            }
            return (Data(), HTTPTestHelpers.makeResponse(url: request.url, statusCode: 401))
        }

        let sut = AuthenticatedHTTPClient(
            decoratee: decoratee,
            tokenStorage: tokenStorage,
            now: { baseDate },
            refreshTokens: { usedRefreshToken in
                try await Task.sleep(for: .milliseconds(20))
                await refreshRecorder.record(refreshToken: usedRefreshToken)
                return refreshedTokens
            }
        )

        let meURL = try #require(URL(string: "https://example.test/api/v1/me"))
        let progressURL = try #require(URL(string: "https://example.test/api/v1/me/progress"))

        async let firstCall = sut.data(URLRequest(url: meURL))
        async let secondCall = sut.data(URLRequest(url: progressURL))
        let (firstResult, secondResult) = try await (firstCall, secondCall)

        #expect(firstResult.1.statusCode == 200)
        #expect(secondResult.1.statusCode == 200)
        #expect(await refreshRecorder.tokens == ["old-refresh"])
        let requests = await decoratee.receivedRequests
        #expect(requests.count == 2)
        #expect(requests.allSatisfy { $0.value(forHTTPHeaderField: "Authorization") == "Bearer fresh-access" })
    }

    @Test("Proactive refresh via refreshClient computes expiresAt from local now plus expiresIn")
    func proactiveRefreshViaRefreshClientUsesLocalNowPlusExpiresIn() async throws {
        let initialTokens = AuthFixtures.authTokens(
            accessToken: "expired-access",
            refreshToken: "old-refresh",
            expiresAt: baseDate.addingTimeInterval(-10)
        )
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: initialTokens)
        let refreshClient = MockAPIClient { _ in AuthFixtures.authResponseData }
        let decoratee = MockHTTPClient { request in
            (Data("ok".utf8), HTTPTestHelpers.makeResponse(url: request.url, statusCode: 200))
        }

        let sut = AuthenticatedHTTPClient(
            decoratee: decoratee,
            tokenStorage: tokenStorage,
            refreshClient: refreshClient,
            now: { baseDate },
            onSessionExpired: {}
        )

        let url = try #require(URL(string: "https://example.test/api/v1/me"))
        let (_, response) = try await sut.data(URLRequest(url: url))

        #expect(response.statusCode == 200)
        let savedTokens = try #require(await tokenStorage.tokens)
        #expect(savedTokens.accessToken == "access-123")
        #expect(savedTokens.refreshToken == "refresh-456")
        #expect(savedTokens.expiresAt == baseDate.addingTimeInterval(3600))
    }
}
