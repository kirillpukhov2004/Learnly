//
//  CatalogBuilding.swift
//  Learnly
//
//  Created by Kirill Pukhov on 30.11.2026.
//

@MainActor
protocol CatalogBuilding: Sendable {
    func build(appRouter: AppRouter, repository: any CourseRepository) -> CatalogView
}
