//
//  AuthApp.swift
//  AuthInterface
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import SwiftUI
import Auth
import AuthInterface
import AuthenticationInterface
import AuthorizationTesting

@main
struct AuthApp: App {
    private let assembly: any AuthAssembly = LiveAuthAssembly()
    private let authSessionService: any AuthSessionService = MockAuthSessionService()

    var body: some Scene {
        WindowGroup {
            assembly.build(authSessionService: authSessionService)
        }
    }
}
