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
        @Bindable var navigation = router.catalogNavigationRouter
        return AnyView(
            AppTabView(
                router: router,
                makeCatalogView: {
                    container.catalogAssembly.build(
                        path: $navigation.path,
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
