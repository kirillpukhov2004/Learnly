//
//  ProfilePresenter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 07.12.2026.
//

import Foundation

@MainActor
@Observable
final class ProfilePresenter {
    private let interactor: ProfileInteractor
    private let router: ProfileRouter

    init(interactor: ProfileInteractor, router: ProfileRouter) {
        self.interactor = interactor
        self.router = router
    }
}
