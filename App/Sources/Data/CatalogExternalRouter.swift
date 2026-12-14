//
//  CatalogExternalRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import Foundation
import CoreModels
import CatalogInterface

final class LiveCatalogExternalRouter: CatalogExternalRouter {
    private let mainTabRouter: MainTabRouter

    init(mainTabRouter: MainTabRouter) {
        self.mainTabRouter = mainTabRouter
    }

    func openLessonPlayer(for item: ContinueWatching) {
        mainTabRouter.catalogNavigationRouter.path.append(CatalogExternalRoute.lessonPlayer(item))
    }

    func openCourseDetails(_ courseID: UUID) {
        mainTabRouter.catalogNavigationRouter.path.append(CatalogExternalRoute.courseDetails(courseID))
    }
}
