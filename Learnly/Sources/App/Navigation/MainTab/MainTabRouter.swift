//
//  MainTabRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Core
import Observation

@MainActor
@Observable
final class MainTabRouter {
    var selectedTab: AppTab

    var catalogNavigationRouter: TabNavigationRouter
    var shortsNavigationRouter: TabNavigationRouter
    var profileNavigationRouter: TabNavigationRouter

    init(
        selectedTab: AppTab = .catalog,
        catalogNavigationRouter: TabNavigationRouter = TabNavigationRouter(),
        shortsNavigationRouter: TabNavigationRouter = TabNavigationRouter(),
        profileNavigationRouter: TabNavigationRouter = TabNavigationRouter()
    ) {
        self.selectedTab = selectedTab
        self.catalogNavigationRouter = catalogNavigationRouter
        self.shortsNavigationRouter = shortsNavigationRouter
        self.profileNavigationRouter = profileNavigationRouter
    }
}
