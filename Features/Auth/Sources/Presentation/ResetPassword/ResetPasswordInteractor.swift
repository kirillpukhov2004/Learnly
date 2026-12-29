//
//  ResetPasswordInteractor.swift
//  Auth
//
//  Created by Kirill Pukhov on 16.12.2026.
//

import AuthenticationInterface

final class ResetPasswordInteractor: Sendable {
    private let authSessionService: any AuthSessionService

    init(authSessionService: any AuthSessionService) {
        self.authSessionService = authSessionService
    }

    func resetPassword(token: String, newPassword: String) async throws {
        try await authSessionService.resetPassword(token: token, newPassword: newPassword)
    }
}
