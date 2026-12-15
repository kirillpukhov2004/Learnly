//
//  AuthGateInteractor.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import AuthenticationInterface

final class AuthGateInteractor: Sendable {
    private let authSessionService: any AuthSessionService

    init(authSessionService: any AuthSessionService) {
        self.authSessionService = authSessionService
    }

    func stateStream() async -> AsyncStream<AuthSessionState> {
        await authSessionService.stateStream()
    }

    func restoreSession() async {
        await authSessionService.restoreSession()
    }
}
