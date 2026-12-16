//
//  ForgotPasswordRouter.swift
//  Auth
//
//  Created by Kirill Pukhov on 16.12.2026.
//

import AuthInterface

@MainActor
final class ForgotPasswordRouter {
    private let stackNavigator: any StackNavigator

    init(stackNavigator: any StackNavigator) {
        self.stackNavigator = stackNavigator
    }

    func close() {
        stackNavigator.pop()
    }
}
