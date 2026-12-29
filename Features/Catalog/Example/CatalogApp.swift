//
//  CatalogApp.swift
//  CatalogExample
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import SwiftUI
import Navigation
import Observation
import CoreModels
import Catalog
import CatalogInterface
import CatalogTesting

@MainActor
@Observable
final class ExampleCatalogExternalRouter: CatalogExternalRouter, StackNavigator {
    var path = NavigationPath()

    func push(_ item: any Hashable) { path.append(item) }
    func pop() { if !path.isEmpty { path.removeLast() } }
    func popToRoot() { path = NavigationPath() }

    var lastEvent: String?

    func openLessonPlayer(for item: ContinueWatching) {
        lastEvent = "Opened Lesson: \(item.lessonTitle)"
    }
}

@main
struct CatalogApp: App {
    @State private var externalRouter = ExampleCatalogExternalRouter()

    private let assembly: any CatalogAssembly = LiveCatalogAssembly()
    private let courseRepository: any CourseRepository = MockCourseRepository()

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $externalRouter.path) {
                assembly.build(
                    stackNavigator: externalRouter,
                    continueWatching: { [] },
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
