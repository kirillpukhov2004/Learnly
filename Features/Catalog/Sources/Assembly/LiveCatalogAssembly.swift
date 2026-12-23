//
//  CatalogAssembly.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import SwiftUI
import CatalogInterface

public struct LiveCatalogAssembly: CatalogAssembly {
    @MainActor
    public func build(
        path: Binding<NavigationPath>,
        externalRouter: any CatalogExternalRouter,
        repository: any CourseRepository
    ) -> AnyView {
        let router = CatalogRouter(path: path)
        let interactor = CatalogInteractor(repository: repository)
        let presenter = CatalogPresenter(interactor: interactor, router: router)
        let courseAssembly = CourseAssembly(repository: repository, externalRouter: externalRouter)
        return AnyView(CatalogView(presenter: presenter, courseAssembly: courseAssembly))
    }

    public init() {}
}
