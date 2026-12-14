//
//  LiveProfileExternalRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import SwiftUI
import CoreModels
import ProfileInterface

final class LiveProfileExternalRouter: ProfileExternalRouter {
    let mainTabRouter: MainTabRouter

    init(mainTabRouter: MainTabRouter) {
        self.mainTabRouter = mainTabRouter
    }

    func openCatalog() {
        mainTabRouter.profileNavigationRouter.path.append(ProfileExternalRoute.catalog)
    }

    func openLessonPlayer(for item: ContinueWatching) {
        mainTabRouter.profileNavigationRouter.path.append(ProfileExternalRoute.lessonPlayer(item))
    }
}
