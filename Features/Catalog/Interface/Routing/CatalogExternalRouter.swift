//
//  CatalogExternalRouter.swift
//  CatalogInterface
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import Foundation
import CoreModels

@MainActor
public protocol CatalogExternalRouter: Sendable {
    func openLessonPlayer(for item: ContinueWatching)
    func openCourseDetails(_ courseID: UUID)
}
