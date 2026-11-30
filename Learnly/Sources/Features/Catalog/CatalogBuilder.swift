//
//  CatalogBuilder.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Foundation

struct CatalogBuilder: CatalogBuilding {
    func build(appRouter: AppRouter, repository: any CourseRepository) -> CatalogView {
        let router = CatalogRouter(appRouter: appRouter)
        let interactor = CatalogInteractor(repository: repository)
        let presenter = CatalogPresenter(interactor: interactor, router: router)
        return CatalogView(presenter: presenter)
    }
}
