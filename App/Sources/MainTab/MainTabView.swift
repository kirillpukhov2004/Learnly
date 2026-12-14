//
//  MainTabView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import SwiftUI

struct MainTabView: View {
    @State private var router: MainTabRouter

    private let makeCatalogView: () -> AnyView
    private let makeShortsView: () -> AnyView
    private let makeProfileView: () -> AnyView

    init(
        router: MainTabRouter,
        makeCatalogView: @escaping () -> AnyView,
        makeShortsView: @escaping () -> AnyView,
        makeProfileView: @escaping () -> AnyView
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
                    .navigationDestination(for: CatalogExternalRoute.self) {
                        destination(for: $0)
                    }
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

    @ViewBuilder
    func destination(for route: CatalogExternalRoute) -> some View {
        switch route {
        case .courseDetails(let courseID):
            CourseView(courseID: courseID)
        case .lessonPlayer(let item):
            LessonPlayerView(item: item)
        }
    }
}
