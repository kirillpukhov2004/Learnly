//
//  LiveProfileExternalRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import CoreModels
import ProfileInterface

final class LiveProfileExternalRouter: ProfileExternalRouter {
    weak var appTabRouter: AppTabRouter?

    func openCatalog() {
        appTabRouter?.selectedTab = .catalog
    }

    func openLessonPlayer(for item: ContinueWatching) {
        appTabRouter?.profileNavigationRouter.path.append(ProfileExternalRoute.lessonPlayer(item))
    }
}
