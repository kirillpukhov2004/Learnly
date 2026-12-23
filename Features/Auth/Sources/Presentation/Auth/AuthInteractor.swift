//
//  AuthInteractor.swift
//  Learnly
//
//  Created by Kirill Pukhov on 03.12.2026.
//

import Foundation
import AuthenticationInterface

@MainActor
final class AuthInteractor {
    private let authSessionService: any AuthSessionService

    init(authSessionService: any AuthSessionService) {
        self.authSessionService = authSessionService
    }

    func login(email: String, password: String) async throws {
        try await authSessionService.logIn(email: email, password: password)
    }

    func loginWithGitHub() async throws {
        try await authSessionService.logInWithGitHub()
    }

    func signup(email: String, password: String, name: String?) async throws {
        try await authSessionService.signUp(email: email, password: password, name: name)
    }

    func resetPassword(newPassword: String) async throws {
        try await authSessionService.resetPassword(token: "", newPassword: newPassword)
    }

    func consumeNotice() async -> AuthNotice? {
        await authSessionService.consumeNotice()
    }
}
