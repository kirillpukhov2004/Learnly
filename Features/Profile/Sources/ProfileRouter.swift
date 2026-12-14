//
//  ProfileRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 07.12.2026.
//

import CoreModels
import ProfileInterface

@MainActor
final class ProfileRouter {
    private let externalRouter: any ProfileExternalRouter

    init(externalRouter: any ProfileExternalRouter) {
        self.externalRouter = externalRouter
    }

    func openCatalog() {
        externalRouter.openCatalog()
    }

    func openLessonPlayer(for item: ContinueWatching) {
        externalRouter.openLessonPlayer(for: item)
    }
}
