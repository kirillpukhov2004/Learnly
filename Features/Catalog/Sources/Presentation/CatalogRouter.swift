//
//  CatalogRouter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import SwiftUI
import CatalogInterface

enum CatalogRoute: Hashable, Sendable {
    case courseDetails(UUID)
}

@MainActor
final class CatalogRouter {
    private let externalRouter: any CatalogExternalRouter

    init(externalRouter: any CatalogExternalRouter) {
        self.externalRouter = externalRouter
    }

    func showCourseDetails(with id: UUID) {
        externalRouter.openCourseDetails(id)
    }
}
