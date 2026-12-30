//
//  TabNavigationRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 03.12.2026.
//

import Foundation
import Navigation
import Observation
import SwiftUI

@MainActor
@Observable
final class TabNavigationRouter: StackNavigator {
    var path: NavigationPath

    func push(_ item: any Hashable) {
        path.append(item)
    }

    func pop() {
        if !path.isEmpty { path.removeLast() }
    }

    func popToRoot() {
        path = NavigationPath()
    }

    init(path: NavigationPath = NavigationPath()) {
        self.path = path
    }
}
