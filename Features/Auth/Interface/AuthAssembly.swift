//
//  AuthAssembly.swift
//  AuthInterface
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import SwiftUI
import AuthorizationInterface

public protocol AuthAssembly {
    @MainActor
    func build(authSessionService: any AuthSessionService) -> AnyView
}
