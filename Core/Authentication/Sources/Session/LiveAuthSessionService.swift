//
//  LiveAuthSessionService.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation
import AuthenticationInterface
import NetworkingInterface

public final actor LiveAuthSessionService: AuthSessionService {
    private let repository: any AuthRepository
    private var state: AuthSessionState = .loading
    private var pendingNotice: AuthNotice?
    private var continuations: [UUID: AsyncStream<AuthSessionState>.Continuation] = [:]

    // MARK: - Lifecycle

    public init(repository: any AuthRepository) {
        self.repository = repository
    }

    // MARK: - State Observation

    public func stateStream() async -> AsyncStream<AuthSessionState> {
        let id = UUID()
        return AsyncStream { continuation in
            continuation.yield(state)
            continuations[id] = continuation
            continuation.onTermination = { [weak self] _ in
                Task { await self?.removeContinuation(with: id) }
            }
        }
    }

    // MARK: - Authentication

    public func restoreSession() async {
        updateState(.loading)
        do {
            if let user = try await repository.restoreSession() {
                updateState(.authenticated(user))
            } else {
                updateState(.unauthenticated)
            }
        } catch is CancellationError {
            return
        } catch {
            if isAuthenticationFailure(error) {
                try? await repository.clearSession()
                updateState(.unauthenticated)
            } else {
                updateState(.restoreFailed(error.localizedDescription))
            }
        }
    }

    public func signUp(email: String, password: String, name: String?) async throws {
        let user = try await repository.signUp(email: email, password: password, name: name)
        updateState(.authenticated(user))
    }

    public func logIn(email: String, password: String) async throws {
        let user = try await repository.logIn(email: email, password: password)
        updateState(.authenticated(user))
    }

    public func logInWithGitHub() async throws {
        let user = try await repository.logInWithGitHub()
        updateState(.authenticated(user))
    }

    // MARK: - Account Management

    public func logOut() async throws {
        try await repository.logOut()
        updateState(.unauthenticated)
    }

    public func forgotPassword(email: String) async throws {
        try await repository.forgotPassword(email: email)
        pendingNotice = .resettingPassword
    }

    public func resetPassword(token: String, newPassword: String) async throws {
        let user = try await repository.resetPassword(token: token, newPassword: newPassword)
        updateState(.authenticated(user))
        pendingNotice = nil
    }

    public func deleteAccount() async throws {
        try await repository.deleteAccount()
        pendingNotice = .accountDeleted
        updateState(.unauthenticated)
    }

    public func consumeNotice() async -> AuthNotice? {
        defer { pendingNotice = nil }
        return pendingNotice
    }

    public func invalidateSession() async {
        try? await repository.clearSession()
        updateState(.unauthenticated)
    }

    // MARK: - Private Helpers

    private func updateState(_ newState: AuthSessionState) {
        guard state != newState else { return }
        state = newState
        for continuation in continuations.values {
            continuation.yield(newState)
        }
    }

    private func removeContinuation(with id: UUID) {
        continuations[id] = nil
    }

    private func isAuthenticationFailure(_ error: any Error) -> Bool {
        if case HTTPClientError.authenticationRequired = error {
            return true
        }
        if case APIClientError.server(statusCode: let statusCode, _) = error {
            return [400, 401, 403].contains(statusCode)
        }
        return false
    }
}
