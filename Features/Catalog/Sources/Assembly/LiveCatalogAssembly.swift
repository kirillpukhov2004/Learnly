//
//  CatalogAssembly.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import SwiftUI
import CoreModels
import Navigation
import CatalogInterface

public struct LiveCatalogAssembly: CatalogAssembly {
    @MainActor
    public func build(
        stackNavigator: any StackNavigator,
        continueWatching: @escaping @Sendable () async throws -> [ContinueWatching],
        externalRouter: any CatalogExternalRouter,
        repository: any CourseRepository
    ) -> AnyView {
        let router = CatalogRouter(navigator: stackNavigator)
        let interactor = CatalogInteractor(repository: repository, continueWatching: continueWatching)
        let presenter = CatalogPresenter(interactor: interactor, router: router)
        let courseAssembly = CourseAssembly(repository: repository, externalRouter: externalRouter)
        return AnyView(CatalogView(presenter: presenter, courseAssembly: courseAssembly))
    }

    public init() {}
}
