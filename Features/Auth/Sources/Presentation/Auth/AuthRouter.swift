//
//  AuthRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 03.12.2026.
//

import AuthInterface


@MainActor
final class AuthRouter {
    private let stackNavigator: any StackNavigator

    init(stackNavigator: any StackNavigator) {
        self.stackNavigator = stackNavigator
    }

    func openForgotPassword(initialEmail: String) {
        stackNavigator.push(AuthRoute.forgotPassword(initialEmail: initialEmail))
    }
}
