//
//  CatalogRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import SwiftUI

enum CatalogRoute: Hashable, Sendable {
    case courseDetails(UUID)
}

@MainActor
final class CatalogRouter {
    private let navigationRouter: TabNavigationRouter

    init(navigationRouter: TabNavigationRouter) {
        self.navigationRouter = navigationRouter
    }

    func showCourseDetails(with id: UUID) {
        navigationRouter.path.append(CatalogRoute.courseDetails(id))
    }
}
