//
//  AuthGateView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import SwiftUI

struct AuthGateView: View {
    @State private var presenter: AuthGatePresenter

    private let makeAuthView: () -> AnyView
    private let makeAppTabView: () -> AnyView

    init(
        presenter: AuthGatePresenter,
        makeAuthView: @escaping () -> AnyView,
        makeAppTabView: @escaping () -> AnyView
    ) {
        self._presenter = State(initialValue: presenter)
        self.makeAuthView = makeAuthView
        self.makeAppTabView = makeAppTabView
    }

    var body: some View {
        NavigationStack(path: $presenter.path) {
            Group {
                switch presenter.state {
                case .loading:
                    ProgressView()
                case .unauthenticated:
                    makeAuthView()
                case .authenticated:
                    makeAppTabView()
                case .restoreFailed(let message):
                    ContentUnavailableView {
                        Label("Connection Error", systemImage: "wifi.exclamationmark")
                    } description: {
                        Text(message)
                    } actions: {
                        Button("Retry") {
                            Task { await presenter.retryRestoreSession() }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
        }
        .task {
            await presenter.task()
        }
        .onOpenURL { url in
            presenter.handleOpenURL(url)
        }
    }
}
