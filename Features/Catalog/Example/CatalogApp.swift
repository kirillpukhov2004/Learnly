//
//  CatalogApp.swift
//  CatalogExample
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import SwiftUI
import Observation
import CoreModels
import Catalog
import CatalogInterface
import CatalogTesting

@MainActor
@Observable
final class ExampleCatalogExternalRouter: CatalogExternalRouter {
    var lastEvent: String?

    func openLessonPlayer(for item: ContinueWatching) {
        lastEvent = "Opened Lesson: \(item.lessonTitle)"
    }

    func openCourseDetails(_ courseID: UUID) {
        lastEvent = "Opened Course: \(courseID.uuidString)"
    }
}

@main
struct CatalogApp: App {
    @State private var externalRouter = ExampleCatalogExternalRouter()

    private let assembly: any CatalogAssembly = LiveCatalogAssembly()
    private let courseRepository: any CourseRepository = MockCourseRepository()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                assembly.build(
                    externalRouter: externalRouter,
                    repository: courseRepository
                )
            }
            .alert(
                "Router Event",
                isPresented: Binding(
                    get: { externalRouter.lastEvent != nil },
                    set: { if !$0 { externalRouter.lastEvent = nil } }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(externalRouter.lastEvent ?? "")
            }
        }
    }
}
