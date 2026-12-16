//
//  AuthGatePresenter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import SwiftUI
import Observation
import AuthenticationInterface

@MainActor
@Observable
final class AuthGatePresenter {
    private let interactor: AuthGateInteractor
    private let router: AuthGateRouter

    private(set) var state: AuthSessionState = .loading

    var path: NavigationPath {
        get { router.path }
        set { router.path = newValue }
    }

    init(interactor: AuthGateInteractor, router: AuthGateRouter) {
        self.interactor = interactor
        self.router = router
    }

    func task() async {
        let stream = await interactor.stateStream()
        async let restore: Void = interactor.restoreSession()
        for await state in stream {
            self.state = state
        }
        await restore
    }

    func retryRestoreSession() async {
        await interactor.restoreSession()
    }
}
