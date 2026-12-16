//
//  AuthGateRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import SwiftUI
import Observation
import AuthInterface

@MainActor
@Observable
final class AuthGateRouter: StackNavigator {
    var path = NavigationPath() {
        didSet {
            if path.count < shadowStack.count {
                shadowStack.removeLast(shadowStack.count - path.count)
            }
        }
    }

    @ObservationIgnored
    private var shadowStack: [AnyHashable] = []

    func push(_ item: any Hashable) {
        let wrapped = AnyHashable(item)
        guard shadowStack.last != wrapped else { return }
        shadowStack.append(wrapped)
        path.append(item)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        shadowStack.removeAll()
        path = NavigationPath()
    }
}
