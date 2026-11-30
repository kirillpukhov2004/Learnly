//
//  AppContainer.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Foundation

@MainActor
final class AppContainer {
    let courseRepository: any CourseRepository

    let catalogBuilder: any CatalogBuilding

    init(
        courseRepository: any CourseRepository = MockCourseRepository(),
        catalogBuilder: any CatalogBuilding = CatalogBuilder()
    ) {
        self.courseRepository = courseRepository

        self.catalogBuilder = catalogBuilder
    }
}
