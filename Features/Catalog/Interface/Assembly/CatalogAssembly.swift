//
//  CatalogAssembly.swift
//  Catalog
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import SwiftUI
import CoreModels
import Navigation

public protocol CatalogAssembly {
    @MainActor
    func build(
        stackNavigator: any StackNavigator,
        continueWatching: @escaping @Sendable () async throws -> [ContinueWatching],
        externalRouter: any CatalogExternalRouter,
        repository: any CourseRepository
    ) -> AnyView
}
