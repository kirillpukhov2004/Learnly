//
//  ResetPasswordPresenterTests.swift
//  AuthTests
//
//  Created by Kirill Pukhov on 29.12.2026.
//

import Foundation
import Testing
@testable import Auth
import AuthenticationInterface
import AuthenticationTesting
import NetworkingInterface
import Navigation

@Suite
@MainActor
struct ResetPasswordPresenterTests {
    @Test("Successful submit trims token, calls service, and finishes flow")
    func successfulSubmit() async {
        let recorder = ResetPasswordCallRecorder()
        let navigator = SpyStackNavigator()
        let service = MockAuthSessionService(resetPassowrdHandler: { token, newPassword in
            await recorder.record(token: token, newPassword: newPassword)
        })
        let sut = makeSUT(service: service, navigator: navigator, token: "  reset-token-123  ")
        sut.newPassword = "newPassword123"
        sut.confirmPassword = "newPassword123"

        sut.submit()
        await waitUntilIdle(sut)

        #expect(sut.isLoading == false)
        #expect(sut.submissionError == nil)
        #expect(navigator.popToRootCallCount == 1)
        #expect(await recorder.calls == [
            .init(token: "reset-token-123", newPassword: "newPassword123")
        ])
    }

    @Test("Expired or invalid code with empty reason shows fallback error", arguments: [400, 401, 410])
    func expiredCodeEmptyReasonShowsFallbackError(statusCode: Int) async {
        let navigator = SpyStackNavigator()
        let service = MockAuthSessionService(resetPassowrdHandler: { _, _ in
            throw APIClientError.server(statusCode: statusCode, reason: "   ")
        })
        let sut = makeSUT(service: service, navigator: navigator, token: "expired-token")
        sut.newPassword = "newPassword123"
        sut.confirmPassword = "newPassword123"

        sut.submit()
        await waitUntilIdle(sut)

        #expect(sut.isLoading == false)
        #expect(sut.submissionError == "The reset code is invalid or has expired. Please request a new one.")
        #expect(navigator.popToRootCallCount == 0)

        sut.newPassword = "updatedPassword123"
        #expect(sut.submissionError == nil)
    }

    @Test("Expired code with server reason surfaces trimmed message")
    func expiredCodeWithServerReason() async {
        let navigator = SpyStackNavigator()
        let service = MockAuthSessionService(resetPassowrdHandler: { _, _ in
            throw APIClientError.server(statusCode: 410, reason: "  Reset token has expired.  ")
        })
        let sut = makeSUT(service: service, navigator: navigator, token: "expired-token")
        sut.newPassword = "newPassword123"
        sut.confirmPassword = "newPassword123"

        sut.submit()
        await waitUntilIdle(sut)

        #expect(sut.isLoading == false)
        #expect(sut.submissionError == "Reset token has expired.")
        #expect(navigator.popToRootCallCount == 0)
    }
}

private extension ResetPasswordPresenterTests {
    func makeSUT(
        service: MockAuthSessionService = MockAuthSessionService(),
        navigator: SpyStackNavigator = SpyStackNavigator(),
        token: String = "valid-token"
    ) -> ResetPasswordPresenter {
        let interactor = ResetPasswordInteractor(authSessionService: service)
        let router = ResetPasswordRouter(stackNavigator: navigator)
        return ResetPasswordPresenter(interactor: interactor, router: router, token: token)
    }

    func waitUntilIdle(_ presenter: ResetPasswordPresenter) async {
        for _ in 0..<20 where presenter.isLoading {
            await Task.yield()
        }
        var remainingSleeps = 200
        while presenter.isLoading, remainingSleeps > 0 {
            remainingSleeps -= 1
            try? await Task.sleep(for: .milliseconds(5))
        }
    }
}

private actor ResetPasswordCallRecorder {
    struct Call: Equatable, Sendable {
        let token: String
        let newPassword: String
    }

    private(set) var calls: [Call] = []

    func record(token: String, newPassword: String) {
        calls.append(Call(token: token, newPassword: newPassword))
    }
}

@MainActor
private final class SpyStackNavigator: StackNavigator {
    private(set) var popToRootCallCount = 0

    func push(_ item: any Hashable) {}
    func pop() {}

    func popToRoot() {
        popToRootCallCount += 1
    }
}
