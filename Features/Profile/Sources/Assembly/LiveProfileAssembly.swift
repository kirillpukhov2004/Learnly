//
//  LiveProfileAssembly.swift
//  Learnly
//
//  Created by Kirill Pukhov on 07.12.2026.
//

import SwiftUI
import ProfileInterface
import AuthenticationInterface

public struct LiveProfileAssembly: ProfileAssembly {
    @MainActor
    public func build(
        externalRouter: any ProfileExternalRouter,
        profileRepository: any ProfileRepository,
        authSessionService: any AuthSessionService
    ) -> AnyView {
        let interactor = ProfileInteractor(
            profileRepository: profileRepository,
            authSessionService: authSessionService,
            avatarImageProcessor: LiveAvatarImageProcessor()
        )
        let router = ProfileRouter(externalRouter: externalRouter)
        let presenter = ProfilePresenter(interactor: interactor, router: router)
        return AnyView(ProfileView(presenter: presenter))
    }

    public init() {}
}
