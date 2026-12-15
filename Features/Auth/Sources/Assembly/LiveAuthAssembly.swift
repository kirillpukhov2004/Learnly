//
//  LiveAuthAssembly.swift
//  AuthInterface
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import SwiftUI
import AuthenticationInterface
import AuthInterface

public struct LiveAuthAssembly: AuthAssembly {
    @MainActor
    public func build(authSessionService: any AuthSessionService) -> AnyView {
        let interactor = AuthInteractor(authSessionService: authSessionService)
        let router = AuthRouter()
        let presenter = AuthPresenter(interactor: interactor, router: router)
        return AnyView(AuthView(presenter: presenter))
    }

    public init() {}
}
