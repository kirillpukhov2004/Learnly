//
//  AuthApp.swift
//  AuthInterface
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import SwiftUI
import Navigation
import Auth
import AuthInterface
import AuthenticationInterface
import AuthenticationTesting

@Observable
final class ExampleRouter: StackNavigator {
    var path: NavigationPath = NavigationPath()

    init() {}

    func push(_ item: any Hashable) {
        path.append(item)
    }

    func pop() {
        path.removeLast()
    }

    func popToRoot() {
        path = NavigationPath()
    }
}

@main
struct AuthApp: App {
    private let assembly: any AuthAssembly = LiveAuthAssembly()
    private let authSessionService: any AuthSessionService = MockAuthSessionService()

    @State var router = ExampleRouter()

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                assembly.build(stackNavigator: router, authSessionService: authSessionService)
            }
        }
    }
}
