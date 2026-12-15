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
        externalRouter: any CatalogExternalRouter,
        repository: any CourseRepository
    ) -> AnyView {
        let router = CatalogRouter(externalRouter: externalRouter)
        let interactor = CatalogInteractor(repository: repository)
        let presenter = CatalogPresenter(interactor: interactor, router: router)
        return AnyView(CatalogView(presenter: presenter))
    }

    public init() {}
}
