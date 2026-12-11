//
//  AuthGateAssembly.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import Foundation

enum AuthGateAssembly {
    @MainActor
    static func build(container: AppContainer) -> AuthGateView {
        let interactor = AuthGateInteractor(authSessionService: container.authSessionService)
        let router = AuthGateRouter()
        let presenter = AuthGatePresenter(interactor: interactor, router: router)
        return AuthGateView(
            presenter: presenter,
            makeAuthView: {
                AuthAssembly.build(authSessionService: container.authSessionService)
            },
            makeMainTabView: {
                MainTabAssembly.build(
                    courseRepository: container.courseRepository,
                    profileRepository: container.profileRepository,
                    authSessionService: container.authSessionService
                )
            }
        )
    }
}
