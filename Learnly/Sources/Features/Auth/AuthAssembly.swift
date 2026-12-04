//
//  AuthAssembly.swift
//  Learnly
//
//  Created by Kirill Pukhov on 03.12.2026.
//

import Foundation

enum AuthAssembly {
    @MainActor
    static func build(authSessionService: any AuthSessionServicing) -> AuthView {
        let interactor = AuthInteractor(authSessionService: authSessionService)
        let router = AuthRouter()
        let presenter = AuthPresenter(interactor: interactor, router: router)
        return AuthView(presenter: presenter)
    }
}
