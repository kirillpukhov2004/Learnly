//
//  SpyAuthSessionService.swift
//  AuthenticationTesting
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation
import AuthenticationInterface

public actor SpyAuthSessionService: AuthSessionService {
    // MARK: - Types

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

    public struct ForgotPasswordCall: Equatable, Sendable {
        public let email: String

        public init(email: String) {
            self.email = email
        }
    }

    public struct ResetPasswordCall: Equatable, Sendable {
        public let token: String
        public let newPassword: String

        public init(token: String, newPassword: String) {
            self.token = token
            self.newPassword = newPassword
        }
    }

    // MARK: - Recorded Calls

    public private(set) var stateStreamCallCount = 0
    public private(set) var restoreSessionCallCount = 0
    public private(set) var logInCalls: [LogInCall] = []
    public private(set) var logInWithGitHubCallCount = 0
    public private(set) var signUpCalls: [SignUpCall] = []
    public private(set) var logOutCallCount = 0
    public private(set) var forgotPasswordCalls: [ForgotPasswordCall] = []
    public private(set) var resetPasswordCalls: [ResetPasswordCall] = []
    public private(set) var deleteAccountCallCount = 0
    public private(set) var consumeNoticeCallCount = 0
    public private(set) var invalidateSessionCallCount = 0

    // MARK: - Handlers & Stubs

    private var deleteAccountError: (any Error)?
    private var pendingNotice: AuthNotice?
    private var stateStreamHandler: (@Sendable () async -> AsyncStream<AuthSessionState>)?
    private var restoreSessionHandler: (@Sendable () async -> Void)?
    private var logInHandler: (@Sendable (String, String) async throws -> Void)?
    private var logInWithGitHubHandler: (@Sendable () async throws -> Void)?
    private var signUpHandler: (@Sendable (String, String, String?) async throws -> Void)?
    private var logOutHandler: (@Sendable () async throws -> Void)?
    private var forgotPasswordHandler: (@Sendable (String) async throws -> Void)?
    private var resetPasswordHandler: (@Sendable (String, String) async throws -> Void)?
    private var invalidateSessionHandler: (@Sendable () async -> Void)?

    // MARK: - Lifecycle

    public init(
        deleteAccountError: (any Error)? = nil,
        pendingNotice: AuthNotice? = nil,
        stateStreamHandler: (@Sendable () async -> AsyncStream<AuthSessionState>)? = nil,
        restoreSessionHandler: (@Sendable () async -> Void)? = nil,
        logInHandler: (@Sendable (String, String) async throws -> Void)? = nil,
        logInWithGitHubHandler: (@Sendable () async throws -> Void)? = nil,
        signUpHandler: (@Sendable (String, String, String?) async throws -> Void)? = nil,
        logOutHandler: (@Sendable () async throws -> Void)? = nil,
        forgotPasswordHandler: (@Sendable (String) async throws -> Void)? = nil,
        resetPasswordHandler: (@Sendable (String, String) async throws -> Void)? = nil,
        invalidateSessionHandler: (@Sendable () async -> Void)? = nil
    ) {
        self.deleteAccountError = deleteAccountError
        self.pendingNotice = pendingNotice
        self.stateStreamHandler = stateStreamHandler
        self.restoreSessionHandler = restoreSessionHandler
        self.logInHandler = logInHandler
        self.signUpHandler = signUpHandler
        self.logOutHandler = logOutHandler
        self.forgotPasswordHandler = forgotPasswordHandler
        self.resetPasswordHandler = resetPasswordHandler
        self.invalidateSessionHandler = invalidateSessionHandler
    }

    // MARK: - Configuration

    public func setDeleteAccountError(_ error: (any Error)?) {
        deleteAccountError = error
    }

    public func setPendingNotice(_ notice: AuthNotice?) {
        pendingNotice = notice
    }

    public func setStateStreamHandler(_ handler: (@Sendable () async -> AsyncStream<AuthSessionState>)?) {
        stateStreamHandler = handler
    }

    public func setRestoreSessionHandler(_ handler: (@Sendable () async -> Void)?) {
        restoreSessionHandler = handler
    }

    public func setLogInHandler(_ handler: (@Sendable (String, String) async throws -> Void)?) {
        logInHandler = handler
    }

    public func setSignUpHandler(_ handler: (@Sendable (String, String, String?) async throws -> Void)?) {
        signUpHandler = handler
    }

    public func setLogOutHandler(_ handler: (@Sendable () async throws -> Void)?) {
        logOutHandler = handler
    }

    public func setForgotPasswordHandler(_ handler: (@Sendable (String) async throws -> Void)?) {
        forgotPasswordHandler = handler
    }

    public func setResetPasswordHandler(_ handler: (@Sendable (String, String) async throws -> Void)?) {
        resetPasswordHandler = handler
    }

    public func setInvalidateSessionHandler(_ handler: (@Sendable () async -> Void)?) {
        invalidateSessionHandler = handler
    }

    // MARK: - AuthSessionService

    public func stateStream() async -> AsyncStream<AuthSessionState> {
        stateStreamCallCount += 1
        return await stateStreamHandler?() ?? AsyncStream { $0.finish() }
    }

    public func restoreSession() async {
        restoreSessionCallCount += 1
        await restoreSessionHandler?()
    }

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

    public func logInWithGitHub() async throws {
        logInWithGitHubCallCount += 1
        try await logInWithGitHubHandler?()
    }

    public func logOut() async throws {
        logOutCallCount += 1
        try await logOutHandler?()
    }

    public func forgotPassword(email: String) async throws {
        forgotPasswordCalls.append(ForgotPasswordCall(email: email))
        try await forgotPasswordHandler?(email)
    }

    public func resetPassword(token: String, newPassword: String) async throws {
        resetPasswordCalls.append(ResetPasswordCall(token: token, newPassword: newPassword))
        try await resetPasswordHandler?(token, newPassword)
    }

    public func deleteAccount() async throws {
        deleteAccountCallCount += 1
        if let deleteAccountError {
            throw deleteAccountError
        }
    }

    public func consumeNotice() async -> AuthNotice? {
        consumeNoticeCallCount += 1
        defer { pendingNotice = nil }
        return pendingNotice
    }

    public func invalidateSession() async {
        invalidateSessionCallCount += 1
        await invalidateSessionHandler?()
    }
}
