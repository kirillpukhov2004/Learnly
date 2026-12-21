//
//  MockCatalogExternalRouter.swift
//  CatalogTesting
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import Foundation
import CoreModels
import CatalogInterface

@MainActor
public final class MockCatalogExternalRouter: CatalogExternalRouter {
    public private(set) var openedCourseIDs: [UUID] = []
    public private(set) var openedLessons: [ContinueWatching] = []

    public init() {}

    public func openLessonPlayer(for item: ContinueWatching) {
        openedLessons.append(item)
    }

    public func openCourseDetails(_ courseID: UUID) {
        openedCourseIDs.append(courseID)
    }
}
