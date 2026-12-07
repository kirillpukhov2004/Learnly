//
//  ProfileAssembly.swift
//  Learnly
//
//  Created by Kirill Pukhov on 07.12.2026.
//

import Foundation

enum ProfileAssembly {
    @MainActor
    static func build(tabRouter: MainTabRouter) -> ProfileView {
        let interactor = ProfileInteractor()
        let router = ProfileRouter(tabRouter: tabRouter)
        let presenter = ProfilePresenter(interactor: interactor, router: router)
        return ProfileView(presenter: presenter)
    }
}
