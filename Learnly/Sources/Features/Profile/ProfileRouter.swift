//
//  ProfileRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 07.12.2026.
//

import Foundation

@MainActor
final class ProfileRouter {
    private let tabRouter: MainTabRouter

    init(tabRouter: MainTabRouter) {
        self.tabRouter = tabRouter
    }
}
