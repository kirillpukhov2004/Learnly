//
//  AuthGateAssembly.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import SwiftUI
import Auth

struct AuthGateAssembly: Sendable {
    @MainActor
    static func build(container: any AppContainer) -> AuthGateView {
        let interactor = AuthGateInteractor(authSessionService: container.authSessionService)
        let router = AuthGateRouter()
        let presenter = AuthGatePresenter(interactor: interactor, router: router)
        return AuthGateView(
            presenter: presenter,
            makeAuthView: {
                container.authAssembly.build(
                    stackNavigator: router,
                    authSessionService: container.authSessionService
                )
            },
            makeAppTabView: {
                container.appTabAssembly.build(container: container)
            }
        )
    }
}
