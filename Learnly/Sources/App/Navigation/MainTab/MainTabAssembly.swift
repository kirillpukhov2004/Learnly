//
//  AppTabAssembly.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import Foundation

enum MainTabAssembly {
    @MainActor
    static func build(
        courseRepository: any CourseRepositoring,
        profileRepository: any ProfileRepositoring,
        authSessionService: any AuthSessionServicing
    ) -> MainTabView {
        let router = MainTabRouter()
        return MainTabView(
            router: router,
            makeCatalogView: {
                CatalogAssembly.build(
                    repository: courseRepository,
                    navigationRouter: router.catalogNavigationRouter
                )
            },
            makeShortsView: {
                ShortsView()
            },
            makeProfileView: {
                ProfileAssembly.build(
                    tabRouter: router,
                    profileRepository: profileRepository,
                    authSessionService: authSessionService
                )
            }
        )
    }
}
