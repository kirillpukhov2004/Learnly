//
//  AppContainer.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Foundation

@MainActor
final class AppContainer {
    let courseRepository: CourseRepository

    let catalogBuilder: CatalogBuilding

    init(
        courseRepository: CourseRepository = MockCourseRepository(),
        catalogBuilder: CatalogBuilding = CatalogBuilder()
    ) {
        self.courseRepository = courseRepository

        self.catalogBuilder = catalogBuilder
    }
}
