//
//  LiveAppTabAssembly.swift
//  Learnly
//
//  Created by Kirill Pukhov on 15.12.2026.
//

import SwiftUI
import Catalog

struct LiveAppTabAssembly: AppTabAssembly {
    @MainActor
    func build(container: AppContainer) -> AnyView {
        let router = LiveAppTabRouter()
        return AnyView(
            AppTabView(
                router: router,
                makeCourseView: { courseID in
                    AnyView(CourseView(
                        courseID: courseID,
                        repository: container.courseRepository,
                        router: router.catalogExternalRouter
                    ))
                },
                makeCatalogView: {
                    container.catalogAssembly.build(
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
