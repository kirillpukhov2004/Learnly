//
//  CatalogAssembly.swift
//  Catalog
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import SwiftUI

public protocol CatalogAssembly {
    @MainActor
    func build(
        path: Binding<NavigationPath>,
        externalRouter: any CatalogExternalRouter,
        repository: any CourseRepository
    ) -> AnyView
}
