//
//  LiveAuthAssembly.swift
//  AuthInterface
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import SwiftUI
import Navigation
import AuthenticationInterface
import AuthInterface

public struct LiveAuthAssembly: AuthAssembly {
    @MainActor
    public func build(stackNavigator: any StackNavigator, authSessionService: any AuthSessionService) -> AnyView {
        let interactor = AuthInteractor(authSessionService: authSessionService)
        let router = AuthRouter(stackNavigator: stackNavigator)
        let presenter = AuthPresenter(interactor: interactor, router: router)

        let forgotPasswordAssembly = ForgotPasswordAssembly()
        let resetPasswordAssembly = ResetPasswordAssembly()

        return AnyView(
            AuthView(
                presenter: presenter,
                makeForgotPasswordView: { initialEmail in
                    forgotPasswordAssembly.build(
                        stackNavigator: stackNavigator,
                        authSessionService: authSessionService,
                        initialEmail: initialEmail
                    )
                },
                makeResetPasswordView: { token in
                    resetPasswordAssembly.build(
                        stackNavigator: stackNavigator,
                        authSessionService: authSessionService,
                        token: token
                    )
                }
            )
        )
    }

    public init() {}
}
