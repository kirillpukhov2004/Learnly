//
//  AppTabRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Observation
import CatalogInterface
import ProfileInterface

@MainActor
protocol AppTabRouter: Observable, AnyObject {
    var selectedTab: AppTab { get set }

    var catalogNavigationRouter: TabNavigationRouter { get }
    var shortsNavigationRouter: TabNavigationRouter { get }
    var profileNavigationRouter: TabNavigationRouter { get }

    var catalogExternalRouter: any CatalogExternalRouter { get }
    var profileExternalRouter: any ProfileExternalRouter { get }
}
