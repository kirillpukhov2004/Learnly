//
//  ProfileAssembly.swift
//  ProfileInterface
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import SwiftUI
import AuthenticationInterface

public protocol ProfileAssembly: Sendable {
    @MainActor
    func build(
        externalRouter: any ProfileExternalRouter,
        profileRepository: any ProfileRepository,
        authSessionService: any AuthSessionService
    ) -> AnyView
}
