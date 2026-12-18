//
//  ForgotPasswordRouter.swift
//  Auth
//
//  Created by Kirill Pukhov on 16.12.2026.
//

import Navigation

@MainActor
final class ForgotPasswordRouter {
    private let stackNavigator: any StackNavigator

    init(stackNavigator: any StackNavigator) {
        self.stackNavigator = stackNavigator
    }

    func close() {
        stackNavigator.pop()
    }

    func openResetPassword(token: String) {
        stackNavigator.push(AuthRoute.resetPassword(token: token))
    }
}
