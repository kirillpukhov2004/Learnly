//
//  ForgotPasswordInteractor.swift
//  Auth
//
//  Created by Kirill Pukhov on 16.12.2026.
//

import AuthenticationInterface

final class ForgotPasswordInteractor: Sendable {
    private let authSessionService: any AuthSessionService

    init(authSessionService: any AuthSessionService) {
        self.authSessionService = authSessionService
    }

    func forgotPassword(email: String) async throws {
        try await authSessionService.forgotPassword(email: email)
    }
}
