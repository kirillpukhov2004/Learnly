//
//  ResetPasswordAssembly.swift
//  Auth
//
//  Created by Kirill Pukhov on 16.12.2026.
//

import SwiftUI
import AuthenticationInterface
import Navigation

struct ResetPasswordAssembly: Sendable {
    @MainActor
    func build(
        stackNavigator: any StackNavigator,
        authSessionService: any AuthSessionService,
        token: String
    ) -> AnyView {
        let interactor = ResetPasswordInteractor(authSessionService: authSessionService)
        let router = ResetPasswordRouter(stackNavigator: stackNavigator)
        let presenter = ResetPasswordPresenter(
            interactor: interactor,
            router: router,
            token: token
        )
        return AnyView(ResetPasswordView(presenter: presenter))
    }
}
