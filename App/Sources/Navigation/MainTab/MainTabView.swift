//
//  MainTabView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import SwiftUI

struct MainTabView: View {
    @State private var router: MainTabRouter

    private let makeCatalogView: () -> CatalogView
    private let makeShortsView: () -> ShortsView
    private let makeProfileView: () -> ProfileView

    init(
        router: MainTabRouter,
        makeCatalogView: @escaping () -> CatalogView,
        makeShortsView: @escaping () -> ShortsView,
        makeProfileView: @escaping () -> ProfileView
    ) {
        self._router = State(initialValue: router)
        self.makeCatalogView = makeCatalogView
        self.makeShortsView = makeShortsView
        self.makeProfileView = makeProfileView
    }

    var body: some View {
        TabView(selection: $router.selectedTab) {
            TabNavigationContainer(router: router.catalogNavigationRouter) {
                makeCatalogView()
            }
            .tabItem {
                Label(AppTab.catalog.title, systemImage: AppTab.catalog.systemImage)
            }
            .tag(AppTab.catalog)

            TabNavigationContainer(router: router.shortsNavigationRouter) {
                makeShortsView()
            }
            .tabItem {
                Label(AppTab.shorts.title, systemImage: AppTab.shorts.systemImage)
            }
            .tag(AppTab.shorts)

            TabNavigationContainer(router: router.profileNavigationRouter) {
                makeProfileView()
                    .navigationDestination(for: ProfileExternalRoute.self) { route in
                        destination(for: route)
                    }
            }
            .tabItem {
                Label(AppTab.profile.title, systemImage: AppTab.profile.systemImage)
            }
            .tag(AppTab.profile)
        }
    }
}

extension MainTabView {
    @ViewBuilder
    func destination(for route: ProfileExternalRoute) -> some View {
        switch route {
        case .lessonPlayer(let item):
            LessonPlayerView(item: item)
        }
    }
}
