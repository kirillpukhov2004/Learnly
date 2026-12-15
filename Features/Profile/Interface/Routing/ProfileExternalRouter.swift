//
//  ProfileExternalRouter.swift
//  ProfileInterface
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import CoreModels

@MainActor
public protocol ProfileExternalRouter: Sendable {
    func openCatalog()
    func openLessonPlayer(for item: ContinueWatching)
}
