//
//  CatalogRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import SwiftUI

enum CatalogRoute: Hashable, Sendable {
    case courseDetails(UUID)
}

@MainActor
final class CatalogRouter {
    @Binding private var path: NavigationPath

    init(path: Binding<NavigationPath>) {
        _path = path
    }

    func showCourseDetails(with id: UUID) {
        path.append(CatalogRoute.courseDetails(id))
    }
}
