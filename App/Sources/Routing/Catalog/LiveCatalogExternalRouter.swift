//
//  LiveCatalogExternalRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import Foundation
import CoreModels
import CatalogInterface

final class LiveCatalogExternalRouter: CatalogExternalRouter {
    weak var appTabRouter: AppTabRouter?

    func openLessonPlayer(for item: ContinueWatching) {
        appTabRouter?.catalogNavigationRouter.path.append(CatalogExternalRoute.lessonPlayer(item))
    }

    func openCourseDetails(_ courseID: UUID) {
        appTabRouter?.catalogNavigationRouter.path.append(CatalogExternalRoute.courseDetails(courseID))
    }
}
