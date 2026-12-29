//
//  LiveAppTabAssembly.swift
//  Learnly
//
//  Created by Kirill Pukhov on 15.12.2026.
//

import SwiftUI

struct LiveAppTabAssembly: AppTabAssembly {
    @MainActor
    func build(container: AppContainer) -> AnyView {
        let router = LiveAppTabRouter()
        let profileRepository = container.profileRepository
        return AnyView(
            AppTabView(
                router: router,
                makePlayerView: { container.playerAssembly.build(item: $0) },
                makeCatalogView: {
                    container.catalogAssembly.build(
                        stackNavigator: router.catalogNavigationRouter,
                        continueWatching: { try await profileRepository.fetchContinueWatching() },
                        externalRouter: router.catalogExternalRouter,
                        repository: container.courseRepository
                    )
                },
                makeShortsView: {
                    AnyView(ShortsView())
                },
                makeProfileView: {
                    container.profileAssembly.build(
                        externalRouter: router.profileExternalRouter,
                        profileRepository: container.profileRepository,
                        authSessionService: container.authSessionService
                    )
                }
            )
        )
    }
}
