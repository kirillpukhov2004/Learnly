//
//  MockAuthSessionService.swift
//  AuthorizationTesting
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation
import AuthenticationInterface

public actor MockAuthSessionService: AuthSessionService {
    public struct LogInCall: Equatable, Sendable {
        public let email: String
        public let password: String

        public init(email: String, password: String) {
            self.email = email
            self.password = password
        }
    }

    public struct SignUpCall: Equatable, Sendable {
        public let email: String
        public let password: String
        public let name: String?

        public init(email: String, password: String, name: String?) {
            self.email = email
            self.password = password
            self.name = name
        }
    }

    public private(set) var logInCalls: [LogInCall] = []
    public private(set) var signUpCalls: [SignUpCall] = []
    public private(set) var logOutCallCount = 0
    public private(set) var deleteAccountCallCount = 0
    public private(set) var invalidateSessionCallCount = 0

    private var logInHandler: (@Sendable (String, String) async throws -> Void)?
    private var signUpHandler: (@Sendable (String, String, String?) async throws -> Void)?
    private var forgotPasswordHandler: (@Sendable (String) async throws -> Void)?
    private var resetPassowrdHandler: (@Sendable (String, String) async throws -> Void)?
    private var deleteAccountError: (any Error)?
    private var pendingNotice: AuthNotice?

    public init(
        deleteAccountError: (any Error)? = nil,
        pendingNotice: AuthNotice? = nil,
        logInHandler: (@Sendable (String, String) async throws -> Void)? = nil,
        signUpHandler: (@Sendable (String, String, String?) async throws -> Void)? = nil,
        forgotPasswordHandler: (@Sendable (String) async throws -> Void)? = nil,
        resetPassowrdHandler: (@Sendable (String, String) async throws -> Void)? = nil
    ) {
        self.deleteAccountError = deleteAccountError
        self.pendingNotice = pendingNotice
        self.logInHandler = logInHandler
        self.signUpHandler = signUpHandler
        self.forgotPasswordHandler = forgotPasswordHandler
        self.resetPassowrdHandler = resetPassowrdHandler
    }

    public func setDeleteAccountError(_ error: (any Error)?) {
        deleteAccountError = error
    }

    public func setPendingNotice(_ notice: AuthNotice?) {
        pendingNotice = notice
    }

    public func setLogInHandler(_ handler: (@Sendable (String, String) async throws -> Void)?) {
        logInHandler = handler
    }

    public func setSignUpHandler(_ handler: (@Sendable (String, String, String?) async throws -> Void)?) {
        signUpHandler = handler
    }

    public func stateStream() async -> AsyncStream<AuthSessionState> {
        AsyncStream { $0.finish() }
    }

    public func restoreSession() async {}

    public func signUp(email: String, password: String, name: String?) async throws {
        signUpCalls.append(SignUpCall(email: email, password: password, name: name))
        if let signUpHandler {
            try await signUpHandler(email, password, name)
        }
    }

    public func logIn(email: String, password: String) async throws {
        logInCalls.append(LogInCall(email: email, password: password))
        if let logInHandler {
            try await logInHandler(email, password)
        }
    }

    public func logOut() async throws {
        logOutCallCount += 1
    }

    public func forgotPassword(email: String) async throws {
        try await forgotPasswordHandler?(email)
    }

    public func resetPassword(token: String, newPassword: String) async throws {
        try await resetPassowrdHandler?(token, newPassword)
    }

    public func deleteAccount() async throws {
        deleteAccountCallCount += 1
        if let deleteAccountError {
            throw deleteAccountError
        }
    }

    public func consumeNotice() async -> AuthNotice? {
        defer { pendingNotice = nil }
        return pendingNotice
    }

    public func invalidateSession() async {
        invalidateSessionCallCount += 1
    }
}
