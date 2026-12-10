//
//  ProfileRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 07.12.2026.
//

import Foundation

// MARK: - Routes

enum ProfileRoute: Hashable, Sendable {
    case lessonPlayer(ContinueWatching)
}

// MARK: - ProfileRouter

@MainActor
final class ProfileRouter {
    private let tabRouter: MainTabRouter

    init(tabRouter: MainTabRouter) {
        self.tabRouter = tabRouter
    }

    // MARK: - Navigation

    func openCatalog() {
        tabRouter.selectedTab = .catalog
    }

    func openLessonPlayer(for item: ContinueWatching) {
        tabRouter.profileNavigationRouter.path.append(ProfileRoute.lessonPlayer(item))
    }
}
