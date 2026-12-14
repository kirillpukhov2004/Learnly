//
//  MockProfileExternalRouter.swift
//  ProfileTesting
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import CoreModels
import ProfileInterface

@MainActor
public final class MockProfileExternalRouter: ProfileExternalRouter {
    public private(set) var openCatalogCallCount = 0
    public private(set) var openedLessons: [ContinueWatching] = []

    public init() {}

    public func openCatalog() {
        openCatalogCallCount += 1
    }

    public func openLessonPlayer(for item: ContinueWatching) {
        openedLessons.append(item)
    }
}
