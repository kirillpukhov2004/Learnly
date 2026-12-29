//
//  AuthGatePresenter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import SwiftUI
import Observation
import AuthenticationInterface
import AuthInterface

@MainActor
@Observable
final class AuthGatePresenter {
    private let interactor: AuthGateInteractor
    private let router: AuthGateRouter
    private let deepLinkParser = DeepLinkParser()

    private(set) var state: AuthSessionState = .loading

    @ObservationIgnored
    private var pendingDeepLink: AppDeepLink?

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
            if case .authenticated = state {
                router.popToRoot()
            }
            consumePendingDeepLinkIfPossible()
        }
        await restore
    }

    func retryRestoreSession() async {
        await interactor.restoreSession()
    }

    func handleOpenURL(_ url: URL) {
        guard let deepLink = deepLinkParser.parse(url) else { return }
        pendingDeepLink = deepLink
        consumePendingDeepLinkIfPossible()
    }

    private func consumePendingDeepLinkIfPossible() {
        guard let deepLink = pendingDeepLink else { return }

        switch state {
        case .authenticated:
            pendingDeepLink = nil
        case .unauthenticated:
            pendingDeepLink = nil
            switch deepLink {
            case .resetPassword(let token):
                router.popToRoot()
                router.push(AuthDeepLinkRoute.resetPassword(token: token))
            }
        case .loading, .restoreFailed:
            return
        }
    }
}
