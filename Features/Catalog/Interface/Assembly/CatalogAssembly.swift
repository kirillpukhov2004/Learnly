//
//  CatalogAssembly.swift
//  Catalog
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import SwiftUI

public protocol CatalogAssembly {
    @MainActor
    func build(externalRouter: any CatalogExternalRouter, repository: any CourseRepository) -> AnyView
}
