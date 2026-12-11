//
//  TabNavigationRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 03.12.2026.
//

import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
final class TabNavigationRouter {
    var path: NavigationPath

    init(path: NavigationPath = NavigationPath()) {
        self.path = path
    }
}
