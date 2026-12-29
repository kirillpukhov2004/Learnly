//
//  CatalogRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Foundation
import Navigation

enum CatalogRoute: Hashable, Sendable {
    case courseDetails(UUID)
}

@MainActor
final class CatalogRouter {
    private let navigator: any StackNavigator

    init(navigator: any StackNavigator) {
        self.navigator = navigator
    }

    func showCourseDetails(with id: UUID) {
        navigator.push(CatalogRoute.courseDetails(id))
    }
}
