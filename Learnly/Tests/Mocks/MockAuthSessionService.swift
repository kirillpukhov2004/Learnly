//
//  MockAuthSessionService.swift
//  LearnlyTests
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import Foundation
@testable import Learnly

actor MockAuthSessionService: AuthSessionServicing {
    struct LogInCall: Equatable, Sendable {
        let email: String
        let password: String
    }

    struct SignUpCall: Equatable, Sendable {
        let email: String
        let password: String
        let name: String?
    }

    private(set) var logInCalls: [LogInCall] = []
    private(set) var signUpCalls: [SignUpCall] = []
    private(set) var logOutCallCount = 0
    private(set) var deleteAccountCallCount = 0

    private var logInHandler: (@Sendable (String, String) async throws -> Void)?
    private var signUpHandler: (@Sendable (String, String, String?) async throws -> Void)?
    private var deleteAccountError: (any Error)?
    private var pendingNotice: AuthNotice?

    init(
        deleteAccountError: (any Error)? = nil,
        pendingNotice: AuthNotice? = nil,
        logInHandler: (@Sendable (String, String) async throws -> Void)? = nil,
        signUpHandler: (@Sendable (String, String, String?) async throws -> Void)? = nil
    ) {
        self.deleteAccountError = deleteAccountError
        self.pendingNotice = pendingNotice
        self.logInHandler = logInHandler
        self.signUpHandler = signUpHandler
    }

    func setDeleteAccountError(_ error: (any Error)?) {
        deleteAccountError = error
    }

    func setPendingNotice(_ notice: AuthNotice?) {
        pendingNotice = notice
    }

    func setLogInHandler(_ handler: (@Sendable (String, String) async throws -> Void)?) {
        logInHandler = handler
    }

    func setSignUpHandler(_ handler: (@Sendable (String, String, String?) async throws -> Void)?) {
        signUpHandler = handler
    }

    func stateStream() async -> AsyncStream<AuthSessionState> {
        AsyncStream { $0.finish() }
    }

    func restoreSession() async {}

    func signUp(email: String, password: String, name: String?) async throws {
        signUpCalls.append(SignUpCall(email: email, password: password, name: name))
        if let signUpHandler {
            try await signUpHandler(email, password, name)
        }
    }

    func logIn(email: String, password: String) async throws {
        logInCalls.append(LogInCall(email: email, password: password))
        if let logInHandler {
            try await logInHandler(email, password)
        }
    }

    func logOut() async throws {
        logOutCallCount += 1
    }

    func deleteAccount() async throws {
        deleteAccountCallCount += 1
        if let deleteAccountError {
            throw deleteAccountError
        }
    }

    func consumeNotice() async -> AuthNotice? {
        defer { pendingNotice = nil }
        return pendingNotice
    }

    func invalidateSession() async {}
}
