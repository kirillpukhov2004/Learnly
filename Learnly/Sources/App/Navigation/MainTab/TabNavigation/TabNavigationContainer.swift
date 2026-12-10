//
//  TabNavigationContainer.swift
//  Learnly
//
//  Created by Kirill Pukhov on 03.12.2026.
//

import SwiftUI

struct TabNavigationContainer<Content: View>: View {
    @Bindable var router: TabNavigationRouter

    @ViewBuilder let content: () -> Content

    var body: some View {
        NavigationStack(path: $router.path) {
            content()
        }
    }
}
