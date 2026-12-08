//
//  AuthInteractor.swift
//  Learnly
//
//  Created by Kirill Pukhov on 03.12.2026.
//

import Foundation

@MainActor
final class AuthInteractor {
    private let authSessionService: any AuthSessionServicing

    // MARK: - Lifecycle

    init(authSessionService: any AuthSessionServicing) {
        self.authSessionService = authSessionService
    }

    // MARK: - Actions

    func login(email: String, password: String) async throws {
        try await authSessionService.logIn(email: email, password: password)
    }

    func signup(email: String, password: String, name: String?) async throws {
        try await authSessionService.signUp(email: email, password: password, name: name)
    }

    func consumeNotice() async -> AuthNotice? {
        await authSessionService.consumeNotice()
    }
}
