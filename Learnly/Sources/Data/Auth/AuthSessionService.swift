//
//  AuthSessionService.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

public enum AuthSessionState: Equatable, Sendable {
    case loading
    case unauthenticated
    case authenticated(User)
}

public protocol AuthSessionServicing: Sendable {
    func stateStream() async -> AsyncStream<AuthSessionState>
    func restoreSession() async
    func signUp(email: String, password: String, name: String) async throws
    func logIn(email: String, password: String) async throws
    func logOut() async throws
    func invalidateSession() async
}

public final actor AuthSessionService: AuthSessionServicing {
    private let repository: AuthRepository
    private var state: AuthSessionState = .loading
    private var continuations: [UUID: AsyncStream<AuthSessionState>.Continuation] = [:]

    public init(repository: AuthRepository) {
        self.repository = repository
    }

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

    public func signUp(email: String, password: String, name: String) async throws {
        let user = try await repository.signUp(email: email, password: password, name: name)
        updateState(.authenticated(user))
    }

    public func logIn(email: String, password: String) async throws {
        let user = try await repository.logIn(email: email, password: password)
        updateState(.authenticated(user))
    }

    public func logOut() async throws {
        defer { updateState(.unauthenticated) }
        try await repository.logOut()
    }

    public func invalidateSession() async {
        try? await repository.clearLocalSession()
        updateState(.unauthenticated)
    }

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
