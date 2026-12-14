//
//  AuthGateInteractor.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import Foundation

final class AuthGateInteractor: Sendable {
    private let authSessionService: any AuthSessionServicing

    init(authSessionService: any AuthSessionServicing) {
        self.authSessionService = authSessionService
    }

    func stateStream() async -> AsyncStream<AuthSessionState> {
        await authSessionService.stateStream()
    }

    func restoreSession() async {
        await authSessionService.restoreSession()
    }
}
