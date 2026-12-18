//
//  ResetPasswordRouter.swift
//  Auth
//
//  Created by Kirill Pukhov on 16.12.2026.
//

import Navigation

@MainActor
final class ResetPasswordRouter {
    private let stackNavigator: any StackNavigator

    init(stackNavigator: any StackNavigator) {
        self.stackNavigator = stackNavigator
    }

    func finish() {
        stackNavigator.popToRoot()
    }
}
