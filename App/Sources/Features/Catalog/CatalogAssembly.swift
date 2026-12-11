//
//  CatalogAssembly.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Foundation

enum CatalogAssembly {
    @MainActor
    static func build(
        repository: any CourseRepositoring,
        navigationRouter: TabNavigationRouter
    ) -> CatalogView {
        let router = CatalogRouter(navigationRouter: navigationRouter)
        let interactor = CatalogInteractor(repository: repository)
        let presenter = CatalogPresenter(interactor: interactor, router: router)
        return CatalogView(presenter: presenter)
    }
}
