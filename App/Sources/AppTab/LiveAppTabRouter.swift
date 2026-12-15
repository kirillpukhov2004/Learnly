//
//  LiveAppTabRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 15.12.2026.
//

import Observation
import CatalogInterface
import ProfileInterface

@Observable
final class LiveAppTabRouter: AppTabRouter {
    var selectedTab: AppTab

    let catalogNavigationRouter: TabNavigationRouter
    let shortsNavigationRouter: TabNavigationRouter
    let profileNavigationRouter: TabNavigationRouter

    let catalogExternalRouter: any CatalogExternalRouter
    let profileExternalRouter: any ProfileExternalRouter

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

        let catalogExternalRouter = LiveCatalogExternalRouter()
        self.catalogExternalRouter = catalogExternalRouter

        let profileExternalRouter = LiveProfileExternalRouter()
        self.profileExternalRouter = profileExternalRouter

        catalogExternalRouter.appTabRouter = self
        profileExternalRouter.appTabRouter = self
    }
}
