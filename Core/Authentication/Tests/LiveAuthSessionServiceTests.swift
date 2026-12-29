//
//  LiveAuthSessionServiceTests.swift
//  AuthenticationTests
//
//  Created by Kirill Pukhov on 20.12.2026.
//

import Foundation
import Testing
@testable import Authentication
import AuthenticationInterface
import CoreModels
import NetworkingInterface

@Suite
struct LiveAuthSessionServiceTests {
    @Test("restoreSession emits authenticated when repository returns a user")
    func restoreSessionAuthenticated() async {
        let user = Self.makeUser()
        let repository = StubAuthRepository(restoreResult: .success(user))
        let sut = LiveAuthSessionService(repository: repository)

        let stream = await sut.stateStream()
        var iterator = stream.makeAsyncIterator()
        #expect(await iterator.next() == .loading)

        await sut.restoreSession()

        #expect(await iterator.next() == .authenticated(user))
        #expect(await repository.clearSessionCallCount == 0)
    }

    @Test("restoreSession emits unauthenticated when no tokens are stored")
    func restoreSessionUnauthenticated() async {
        let repository = StubAuthRepository(restoreResult: .success(nil))
        let sut = LiveAuthSessionService(repository: repository)

        let stream = await sut.stateStream()
        var iterator = stream.makeAsyncIterator()
        #expect(await iterator.next() == .loading)

        await sut.restoreSession()

        #expect(await iterator.next() == .unauthenticated)
        #expect(await repository.clearSessionCallCount == 0)
    }

    @Test("restoreSession clears session and logs out on 400/401/403", arguments: [400, 401, 403])
    func restoreSessionAuthFailureLogsOut(statusCode: Int) async {
        let error = APIClientError.server(statusCode: statusCode, reason: "Invalid refresh token.")
        let repository = StubAuthRepository(restoreResult: .failure(error))
        let sut = LiveAuthSessionService(repository: repository)

        let stream = await sut.stateStream()
        var iterator = stream.makeAsyncIterator()
        #expect(await iterator.next() == .loading)

        await sut.restoreSession()

        #expect(await iterator.next() == .unauthenticated)
        #expect(await repository.clearSessionCallCount == 1)
    }

    @Test("restoreSession preserves session on transient error and recovers on retry")
    func restoreSessionTransientFailureAndRetry() async {
        let user = Self.makeUser()
        let repository = StubAuthRepository(restoreResult: .failure(HTTPClientError.noInternet))
        let sut = LiveAuthSessionService(repository: repository)

        let stream = await sut.stateStream()
        var iterator = stream.makeAsyncIterator()
        #expect(await iterator.next() == .loading)

        await sut.restoreSession()

        let failedState = await iterator.next()
        #expect(failedState == .restoreFailed(HTTPClientError.noInternet.localizedDescription))
        #expect(await repository.clearSessionCallCount == 0)

        await repository.setRestoreResult(.success(user))
        await sut.restoreSession()

        #expect(await iterator.next() == .loading)
        #expect(await iterator.next() == .authenticated(user))
    }

    @Test("restoreSession enters restoreFailed on timeout and 503 without clearing session")
    func restoreSessionTimeoutAndServerError() async {
        for error in [
            HTTPClientError.timeout as any Error,
            APIClientError.server(statusCode: 503, reason: "Service unavailable")
        ] {
            let repository = StubAuthRepository(restoreResult: .failure(error))
            let sut = LiveAuthSessionService(repository: repository)
            let stream = await sut.stateStream()
            var iterator = stream.makeAsyncIterator()
            #expect(await iterator.next() == .loading)

            await sut.restoreSession()

            #expect(await iterator.next() == .restoreFailed(error.localizedDescription))
            #expect(await repository.clearSessionCallCount == 0)
        }
    }
}

private extension LiveAuthSessionServiceTests {
    static func makeUser() -> User {
        User(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000001")!,
            email: "alice@learnly.test",
            name: "Alice",
            avatarURL: nil,
            isPasswordSet: true,
            isGitHubLinked: false,
            createdAt: nil
        )
    }
}

private actor StubAuthRepository: AuthRepository {
    private var restoreResult: Result<User?, any Error>
    private(set) var clearSessionCallCount = 0

    init(restoreResult: Result<User?, any Error>) {
        self.restoreResult = restoreResult
    }

    func setRestoreResult(_ result: Result<User?, any Error>) {
        restoreResult = result
    }

    func restoreSession() async throws -> User? {
        try restoreResult.get()
    }

    func signUp(email: String, password: String, name: String?) async throws -> User {
        fatalError("Unused in test")
    }

    func logIn(email: String, password: String) async throws -> User {
        fatalError("Unused in test")
    }

    func logInWithGitHub() async throws -> User {
        fatalError("Unused in test")
    }

    func logOut() async throws {}
    func forgotPassword(email: String) async throws {}

    func resetPassword(token: String, newPassword: String) async throws -> User {
        fatalError("Unused in test")
    }

    func deleteAccount() async throws {}

    func clearSession() async throws {
        clearSessionCallCount += 1
    }
}
