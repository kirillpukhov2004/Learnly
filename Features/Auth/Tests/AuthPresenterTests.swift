//
//  AuthPresenterTests.swift
//  LearnlyTests
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import Foundation
import Testing
@testable import Auth
import AuthInterface
import AuthenticationInterface
import AuthenticationTesting
import NetworkingInterface
import Navigation

@Suite
@MainActor
struct AuthPresenterTests {
    @Test("Initial login state hides errors and disables submit")
    func initialLoginState() {
        let sut = makeSUT()

        #expect(sut.selectedAuthMode == .login)
        #expect(sut.nameError == nil)
        #expect(sut.emailError == nil)
        #expect(sut.passwordError == nil)
        #expect(sut.submissionError == nil)
        #expect(sut.isFormValid == false)
        #expect(sut.isSubmitDisabled == true)
    }

    @Test("didEndEditing validates email format including local-part dot rules")
    func didEndEditingValidatesEmail() {
        let sut = makeSUT()

        for invalidEmail in ["invalid", ".alice@learnly.test", "alice.@learnly.test", "al..ice@learnly.test"] {
            sut.email = invalidEmail
            sut.didEndEditing(.email)
            #expect(sut.emailError == "Please enter a valid email address.")
        }

        sut.email = "alice@learnly.test"
        sut.password = "secret"
        #expect(sut.emailError == nil)
        #expect(sut.isFormValid == true)
        #expect(sut.isSubmitDisabled == false)
    }

    @Test("submit on invalid login returns first invalid field and skips service call")
    func submitInvalidLoginReturnsInvalidField() async {
        let service = MockAuthSessionService()
        let sut = makeSUT(service: service)

        #expect(sut.submit() == .email)
        #expect(sut.emailError == "Please enter your email.")
        #expect(sut.passwordError == "Please enter your password.")

        sut.email = "alice@learnly.test"
        #expect(sut.submit() == .password)
        #expect(sut.emailError == nil)
        #expect(sut.passwordError == "Please enter your password.")
        #expect(await service.logInCalls.isEmpty)
    }

    @Test("Signup validation treats name as optional up to 50 chars and password as 8-72 chars")
    func signupValidationRules() {
        let sut = makeSUT()
        sut.selectedAuthMode = .signup
        sut.email = "alice@learnly.test"

        sut.name = "   "
        sut.password = "1234567"
        #expect(sut.submit() == .password)
        #expect(sut.nameError == nil)
        #expect(sut.passwordError == "Password must be 8–72 characters.")

        sut.password = String(repeating: "a", count: 73)
        #expect(sut.submit() == .password)

        sut.password = "12345678"
        sut.name = String(repeating: "n", count: 51)
        #expect(sut.submit() == .name)
        #expect(sut.nameError == "Name must be 50 characters or fewer.")

        sut.name = String(repeating: "n", count: 50)
        sut.password = String(repeating: "a", count: 72)
        #expect(sut.isFormValid == true)
    }

    @Test("Switching auth mode resets touched errors and transient feedback")
    func switchingAuthModeResetsFeedback() async {
        let service = MockAuthSessionService(
            pendingNotice: .accountDeleted,
            logInHandler: { _, _ in throw APIClientError.server(statusCode: 401, reason: "Unauthorized") }
        )
        let sut = makeSUT(service: service)
        await sut.loadNotice()
        sut.email = "alice@learnly.test"
        sut.password = "wrongpass"

        #expect(sut.submit() == nil)
        await waitUntilIdle(sut)
        #expect(sut.submissionError == "Incorrect email or password.")

        sut.selectedAuthMode = .signup
        #expect(sut.emailError == nil)
        #expect(sut.passwordError == nil)
        #expect(sut.submissionError == nil)
        #expect(sut.noticeMessage == nil)
        #expect(sut.shouldOfferSwitchToLogin == false)
    }

    @Test("Successful login trims email and calls AuthSessionServicing")
    func successfulLogin() async {
        let service = MockAuthSessionService()
        let sut = makeSUT(service: service)
        sut.email = "  alice@learnly.test  "
        sut.password = "password123"

        #expect(sut.submit() == nil)
        await waitUntilIdle(sut)

        #expect(sut.isLoading == false)
        #expect(sut.submissionError == nil)
        #expect(await service.logInCalls == [.init(email: "alice@learnly.test", password: "password123")])
    }

    @Test("Successful signup passes nil for whitespace name and trimmed value otherwise")
    func successfulSignupPassesOptionalName() async {
        let service = MockAuthSessionService()
        let sut = makeSUT(service: service)
        sut.selectedAuthMode = .signup
        sut.email = "alice@learnly.test"
        sut.password = "password123"
        sut.name = "   "

        #expect(sut.submit() == nil)
        await waitUntilIdle(sut)

        sut.name = "  Alice  "
        #expect(sut.submit() == nil)
        await waitUntilIdle(sut)

        #expect(await service.signUpCalls == [
            .init(email: "alice@learnly.test", password: "password123", name: nil),
            .init(email: "alice@learnly.test", password: "password123", name: "Alice")
        ])
    }

    @Test("Signup 409 offers switch to login preserving email and clearing password")
    func signupConflictOffersSwitchToLogin() async {
        let service = MockAuthSessionService(
            signUpHandler: { _, _, _ in throw APIClientError.server(statusCode: 409, reason: "Conflict") }
        )
        let sut = makeSUT(service: service)
        sut.selectedAuthMode = .signup
        sut.email = "alice@learnly.test"
        sut.password = "password123"

        #expect(sut.submit() == nil)
        await waitUntilIdle(sut)

        #expect(sut.submissionError == "An account with this email already exists.")
        #expect(sut.shouldOfferSwitchToLogin == true)

        sut.switchToLoginWithCurrentEmail()
        #expect(sut.selectedAuthMode == .login)
        #expect(sut.email == "alice@learnly.test")
        #expect(sut.password.isEmpty)
        #expect(sut.submissionError == nil)
        #expect(sut.shouldOfferSwitchToLogin == false)
    }

    @Test("400, decoding, and network errors map properly and clear on field edit")
    func serverAndNetworkErrorMapping() async {
        let service = MockAuthSessionService(
            logInHandler: { _, _ in throw APIClientError.server(statusCode: 400, reason: "  Invalid format  ") }
        )
        let sut = makeSUT(service: service)
        sut.email = "alice@learnly.test"
        sut.password = "password123"

        #expect(sut.submit() == nil)
        await waitUntilIdle(sut)
        #expect(sut.submissionError == "Invalid format")

        await service.setLogInHandler { _, _ in throw APIClientError.server(statusCode: 400, reason: "   ") }
        #expect(sut.submit() == nil)
        await waitUntilIdle(sut)
        #expect(sut.submissionError == "Please check the entered information and try again.")

        await service.setLogInHandler { _, _ in throw APIClientError.decoding("Bad JSON") }
        #expect(sut.submit() == nil)
        await waitUntilIdle(sut)
        #expect(sut.submissionError == "Bad JSON")

        await service.setLogInHandler { _, _ in throw HTTPClientError.noInternet }
        #expect(sut.submit() == nil)
        await waitUntilIdle(sut)
        #expect(sut.submissionError == HTTPClientError.noInternet.errorDescription)

        sut.password = "updated123"
        #expect(sut.submissionError == nil)
    }

    @Test("loadNotice consumes accountDeleted notice once and dismissNotice clears it")
    func accountDeletedNoticeLifecycle() async {
        let service = MockAuthSessionService(pendingNotice: .accountDeleted)
        let sut = makeSUT(service: service)

        await sut.loadNotice()
        #expect(sut.noticeMessage == "Your account has been deleted.")

        sut.dismissNotice()
        #expect(sut.noticeMessage == nil)

        await sut.loadNotice()
        #expect(sut.noticeMessage == nil)
    }

    @Test("In-flight submit blocks duplicate submits and cancelSubmission stops cleanly")
    func inFlightSubmitAndCancellation() async {
        let gate = LoginSuspensionGate()
        let service = MockAuthSessionService(logInHandler: { _, _ in
            await gate.signalStarted()
            try await Task.sleep(for: .seconds(10))
        })
        let sut = makeSUT(service: service)
        sut.email = "alice@learnly.test"
        sut.password = "password123"

        #expect(sut.submit() == nil)
        #expect(sut.isLoading == true)
        #expect(sut.isSubmitDisabled == true)
        #expect(sut.submit() == nil)

        await gate.waitUntilStarted()
        #expect(await service.logInCalls.count == 1)

        sut.cancelSubmission()
        await waitUntilIdle(sut)
        #expect(sut.isLoading == false)
        #expect(sut.submissionError == nil)
    }
}

private extension AuthPresenterTests {
    func makeSUT(
        service: MockAuthSessionService = MockAuthSessionService()
    ) -> AuthPresenter {
        let interactor = AuthInteractor(authSessionService: service)
        return AuthPresenter(interactor: interactor, router: AuthRouter(stackNavigator: StubStackNavigator()))
    }

    func waitUntilIdle(_ presenter: AuthPresenter) async {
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

private actor LoginSuspensionGate {
    private var hasStarted = false
    private var waiter: CheckedContinuation<Void, Never>?

    func signalStarted() {
        hasStarted = true
        waiter?.resume()
        waiter = nil
    }

    func waitUntilStarted() async {
        guard !hasStarted else { return }
        await withCheckedContinuation { continuation in
            waiter = continuation
        }
    }
}

@MainActor
private final class StubStackNavigator: StackNavigator {
    func push(_ item: any Hashable) {}
    func pop() {}
    func popToRoot() {}
}
