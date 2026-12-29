//
//  ForgotPasswordAssembly.swift
//  Auth
//
//  Created by Kirill Pukhov on 16.12.2026.
//

import SwiftUI
import AuthenticationInterface
import Navigation

struct ForgotPasswordAssembly: Sendable {
    @MainActor
    func build(
        stackNavigator: any StackNavigator,
        authSessionService: any AuthSessionService,
        initialEmail: String
    ) -> AnyView {
        let interactor = ForgotPasswordInteractor(authSessionService: authSessionService)
        let router = ForgotPasswordRouter(stackNavigator: stackNavigator)
        let presenter = ForgotPasswordPresenter(
            interactor: interactor,
            router: router,
            initialEmail: initialEmail
        )
        return AnyView(ForgotPasswordView(presenter: presenter))
    }
}
