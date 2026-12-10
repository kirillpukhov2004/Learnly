//
//  ProfileAssembly.swift
//  Learnly
//
//  Created by Kirill Pukhov on 07.12.2026.
//

import Foundation

enum ProfileAssembly {
    @MainActor
    static func build(
        tabRouter: MainTabRouter,
        profileRepository: any ProfileRepositoring,
        authSessionService: any AuthSessionServicing
    ) -> ProfileView {
        let interactor = ProfileInteractor(
            profileRepository: profileRepository,
            authSessionService: authSessionService
        )
        let router = ProfileRouter(tabRouter: tabRouter)
        let presenter = ProfilePresenter(interactor: interactor, router: router)
        return ProfileView(presenter: presenter)
    }
}
