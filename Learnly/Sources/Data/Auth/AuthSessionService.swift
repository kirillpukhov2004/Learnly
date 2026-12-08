//
//  AuthSessionService.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

// MARK: - Types

public enum AuthNotice: Equatable, Sendable {
    case accountDeleted
}

public enum AuthSessionState: Equatable, Sendable {
    case loading
    case unauthenticated
    case authenticated(User)
}

// MARK: - Protocol

public protocol AuthSessionServicing: Sendable {
    func stateStream() async -> AsyncStream<AuthSessionState>
    func restoreSession() async
    func signUp(email: String, password: String, name: String?) async throws
    func logIn(email: String, password: String) async throws
    func logOut() async throws
    func deleteAccount() async throws
    func consumeNotice() async -> AuthNotice?
    func invalidateSession() async
}

// MARK: - AuthSessionService

public final actor AuthSessionService: AuthSessionServicing {
    private let repository: any AuthRepositoring
    private var state: AuthSessionState = .loading
    private var pendingNotice: AuthNotice?
    private var continuations: [UUID: AsyncStream<AuthSessionState>.Continuation] = [:]

    // MARK: - Lifecycle

    public init(repository: any AuthRepositoring) {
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
        do {
            if let user = try await repository.restoreSession() {
                updateState(.authenticated(user))
            } else {
                updateState(.unauthenticated)
            }
        } catch {
            print(error.localizedDescription)
            updateState(.unauthenticated)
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

    // MARK: - Account Management

    public func logOut() async throws {
        try await repository.logOut()
        updateState(.unauthenticated)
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
}
