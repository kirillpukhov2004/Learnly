//
//  AuthGateView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import SwiftUI

struct AuthGateView: View {
    @State private var presenter: AuthGatePresenter

    private let makeAuthView: () -> AuthView
    private let makeMainTabView: () -> MainTabView

    init(
        presenter: AuthGatePresenter,
        makeAuthView: @escaping () -> AuthView,
        makeMainTabView: @escaping () -> MainTabView
    ) {
        self._presenter = State(initialValue: presenter)
        self.makeAuthView = makeAuthView
        self.makeMainTabView = makeMainTabView
    }

    var body: some View {
        Group {
            switch presenter.state {
            case .loading:
                ProgressView()
            case .unauthenticated:
                makeAuthView()
            case .authenticated:
                makeMainTabView()
            }
        }
        .task {
            await presenter.task()
        }
    }
}
