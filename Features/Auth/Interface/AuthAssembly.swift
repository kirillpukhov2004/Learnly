//
//  AuthAssembly.swift
//  AuthInterface
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import SwiftUI
import Navigation
import AuthenticationInterface

public protocol AuthAssembly {
    @MainActor
    func build(stackNavigator: any StackNavigator, authSessionService: any AuthSessionService) -> AnyView
}
