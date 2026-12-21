//
//  AuthenticatedHTTPClientTests.swift
//  LearnlyTests
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import Foundation
import Testing
@testable import Authentication
import AuthenticationInterface
import NetworkingInterface
import NetworkingTesting

@Suite
struct AuthenticatedHTTPClientTests {
    @Test("Concurrent 401 responses share a single token refresh and retry with new token")
    func concurrent401SharesSingleRefresh() async throws {
        let initialTokens = AuthFixtures.tokens(
            accessToken: "expired-access",
            refreshToken: "one-time-refresh",
            expiresAt: "2026-12-08T08:00:00Z"
        )
        let refreshedTokens = AuthFixtures.tokens(
            accessToken: "fresh-access",
            refreshToken: "fresh-refresh",
            expiresAt: "2026-12-08T09:00:00Z"
        )
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: initialTokens)
        let barrier = TwoRequestBarrier()
        let refreshRecorder = RefreshRecorder()

        let decoratee = MockHTTPClient { request in
            let authHeader = request.value(forHTTPHeaderField: "Authorization")
            if authHeader == "Bearer expired-access" {
                await barrier.markInitialFailure()
                return (Data(), makeResponse(url: request.url, statusCode: 401))
            }
            if authHeader == "Bearer fresh-access" {
                let path = request.url?.path ?? ""
                return (Data(path.utf8), makeResponse(url: request.url, statusCode: 200))
            }
            return (Data(), makeResponse(url: request.url, statusCode: 500))
        }

        let sut = AuthenticatedHTTPClient(
            decoratee: decoratee,
            tokenStorage: tokenStorage
        ) { usedRefreshToken in
            await barrier.waitForBothFailures()
            try await Task.sleep(for: .milliseconds(20))
            await refreshRecorder.record(refreshToken: usedRefreshToken)
            return refreshedTokens
        }

        let meURL = try #require(URL(string: "https://example.test/api/v1/me"))
        let progressURL = try #require(URL(string: "https://example.test/api/v1/me/progress"))

        async let firstCall = sut.data(URLRequest(url: meURL))
        async let secondCall = sut.data(URLRequest(url: progressURL))
        let (firstResult, secondResult) = try await (firstCall, secondCall)

        #expect(firstResult.1.statusCode == 200)
        #expect(secondResult.1.statusCode == 200)
        #expect(String(data: firstResult.0, encoding: .utf8) == "/api/v1/me")
        #expect(String(data: secondResult.0, encoding: .utf8) == "/api/v1/me/progress")
        #expect(await refreshRecorder.tokens == ["one-time-refresh"])
        #expect(await tokenStorage.tokens == refreshedTokens)
    }

    @Test("Already refreshed storage avoids duplicate refresh call on retry")
    func alreadyRefreshedStorageSkipsRefresh() async throws {
        let initialTokens = AuthFixtures.tokens(
            accessToken: "expired-access",
            refreshToken: "old-refresh",
            expiresAt: "2026-12-08T08:00:00Z"
        )
        let newerTokens = AuthFixtures.tokens(
            accessToken: "newer-access",
            refreshToken: "newer-refresh",
            expiresAt: "2026-12-08T09:00:00Z"
        )
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: initialTokens)
        let refreshRecorder = RefreshRecorder()

        let decoratee = MockHTTPClient { request in
            if request.value(forHTTPHeaderField: "Authorization") == "Bearer expired-access" {
                try await tokenStorage.save(newerTokens)
                return (Data(), makeResponse(url: request.url, statusCode: 401))
            }
            return (Data("ok".utf8), makeResponse(url: request.url, statusCode: 200))
        }

        let sut = AuthenticatedHTTPClient(
            decoratee: decoratee,
            tokenStorage: tokenStorage
        ) { refreshToken in
            await refreshRecorder.record(refreshToken: refreshToken)
            return initialTokens
        }

        let url = try #require(URL(string: "https://example.test/api/v1/me"))
        let (data, response) = try await sut.data(URLRequest(url: url))

        #expect(response.statusCode == 200)
        #expect(String(data: data, encoding: .utf8) == "ok")
        #expect(await refreshRecorder.tokens.isEmpty)
        let requests = await decoratee.receivedRequests
        #expect(requests.count == 2)
        #expect(requests.last?.value(forHTTPHeaderField: "Authorization") == "Bearer newer-access")
    }

    @Test("Refresh failure propagates to all concurrent callers")
    func refreshFailurePropagatesToAllCallers() async throws {
        let initialTokens = AuthFixtures.tokens(
            accessToken: "expired-access",
            refreshToken: "expired-refresh",
            expiresAt: "2026-12-08T08:00:00Z"
        )
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: initialTokens)
        let barrier = TwoRequestBarrier()
        let refreshRecorder = RefreshRecorder()

        let decoratee = MockHTTPClient { request in
            await barrier.markInitialFailure()
            return (Data(), makeResponse(url: request.url, statusCode: 401))
        }

        let sut = AuthenticatedHTTPClient(
            decoratee: decoratee,
            tokenStorage: tokenStorage
        ) { refreshToken in
            await barrier.waitForBothFailures()
            try await Task.sleep(for: .milliseconds(20))
            await refreshRecorder.record(refreshToken: refreshToken)
            throw HTTPClientError.authenticationRequired
        }

        let meURL = try #require(URL(string: "https://example.test/api/v1/me"))
        let progressURL = try #require(URL(string: "https://example.test/api/v1/me/progress"))

        await #expect(throws: HTTPClientError.authenticationRequired) {
            async let firstCall = sut.data(URLRequest(url: meURL))
            async let secondCall = sut.data(URLRequest(url: progressURL))
            _ = try await (firstCall, secondCall)
        }

        #expect(await refreshRecorder.tokens == ["expired-refresh"])
    }

    @Test("Logout during in-flight refresh discards refreshed tokens and skips session expiry callback")
    func logoutDuringInFlightRefreshDoesNotSaveTokens() async throws {
        let initialTokens = AuthFixtures.tokens(
            accessToken: "expired-access",
            refreshToken: "refresh-token",
            expiresAt: "2026-12-08T08:00:00Z"
        )
        let refreshedTokens = AuthFixtures.tokens(
            accessToken: "fresh-access",
            refreshToken: "fresh-refresh",
            expiresAt: "2026-12-08T09:00:00Z"
        )
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: initialTokens)
        let expiryRecorder = SessionExpiryRecorder()

        let decoratee = MockHTTPClient { request in
            (Data(), makeResponse(url: request.url, statusCode: 401))
        }

        let sut = AuthenticatedHTTPClient(
            decoratee: decoratee,
            tokenStorage: tokenStorage,
            onSessionExpired: { Task { await expiryRecorder.record() } },
            refreshTokens: { _ in
                try await tokenStorage.clear()
                return refreshedTokens
            }
        )

        let url = try #require(URL(string: "https://example.test/api/v1/me"))
        await #expect(throws: HTTPClientError.authenticationRequired) {
            _ = try await sut.data(URLRequest(url: url))
        }

        #expect(await tokenStorage.tokens == nil)
        #expect(await expiryRecorder.count == 0)
    }

    @Test("Unrecoverable refresh status clears storage and notifies session expiry once", arguments: [400, 401, 403])
    func unrecoverableRefreshStatusClearsStorageOnce(statusCode: Int) async throws {
        let initialTokens = AuthFixtures.tokens(
            accessToken: "expired-access",
            refreshToken: "dead-refresh",
            expiresAt: "2026-12-08T08:00:00Z"
        )
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: initialTokens)
        let expiryRecorder = SessionExpiryRecorder()

        let refreshClient = MockAPIClient { _ in
            throw APIClientError.server(statusCode: statusCode, reason: "Invalid refresh token.")
        }
        let decoratee = MockHTTPClient { request in
            (Data(), makeResponse(url: request.url, statusCode: 401))
        }

        let sut = AuthenticatedHTTPClient(
            decoratee: decoratee,
            tokenStorage: tokenStorage,
            refreshClient: refreshClient,
            onSessionExpired: { Task { await expiryRecorder.record() } }
        )

        let url = try #require(URL(string: "https://example.test/api/v1/me"))
        await #expect(throws: HTTPClientError.authenticationRequired) {
            _ = try await sut.data(URLRequest(url: url))
        }
        await #expect(throws: HTTPClientError.authenticationRequired) {
            _ = try await sut.data(URLRequest(url: url))
        }

        // Wait briefly for the async Task inside onSessionExpired to complete.
        try await Task.sleep(for: .milliseconds(20))

        #expect(await tokenStorage.tokens == nil)
        #expect(await tokenStorage.clearCallCount == 1)
        #expect(await refreshClient.receivedEndpoints.count == 1)
        #expect(await expiryRecorder.count == 1)
    }

    @Test("Transient refresh failure preserves stored tokens and does not expire session")
    func transientRefreshFailurePreservesTokens() async throws {
        let initialTokens = AuthFixtures.tokens(
            accessToken: "expired-access",
            refreshToken: "valid-refresh",
            expiresAt: "2026-12-08T08:00:00Z"
        )
        let tokenStorage = InMemoryAuthTokenStorage(initialTokens: initialTokens)
        let expiryRecorder = SessionExpiryRecorder()

        let refreshClient = MockAPIClient { _ in
            throw APIClientError.server(statusCode: 503, reason: "Service unavailable")
        }
        let decoratee = MockHTTPClient { request in
            (Data(), makeResponse(url: request.url, statusCode: 401))
        }

        let sut = AuthenticatedHTTPClient(
            decoratee: decoratee,
            tokenStorage: tokenStorage,
            refreshClient: refreshClient,
            onSessionExpired: { Task { await expiryRecorder.record() } }
        )

        let url = try #require(URL(string: "https://example.test/api/v1/me"))
        await #expect(throws: APIClientError.server(statusCode: 503, reason: "Service unavailable")) {
            _ = try await sut.data(URLRequest(url: url))
        }

        try await Task.sleep(for: .milliseconds(20))

        #expect(await tokenStorage.tokens == initialTokens)
        #expect(await tokenStorage.clearCallCount == 0)
        #expect(await expiryRecorder.count == 0)
    }
}

private extension AuthenticatedHTTPClientTests {
    func makeResponse(url: URL?, statusCode: Int) -> HTTPURLResponse {
        HTTPURLResponse(
            url: url ?? URL(string: "https://example.test/")!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
    }
}

private actor RefreshRecorder {
    private(set) var tokens: [String] = []

    func record(refreshToken: String) {
        tokens.append(refreshToken)
    }
}

private actor SessionExpiryRecorder {
    private(set) var count = 0

    func record() {
        count += 1
    }
}

private actor TwoRequestBarrier {
    private var failureCount = 0
    private var waiters: [CheckedContinuation<Void, Never>] = []

    func markInitialFailure() {
        failureCount += 1
        if failureCount >= 2 {
            let pending = waiters
            waiters.removeAll()
            pending.forEach { $0.resume() }
        }
    }

    func waitForBothFailures() async {
        guard failureCount < 2 else { return }
        await withCheckedContinuation { continuation in
            waiters.append(continuation)
        }
    }
}
