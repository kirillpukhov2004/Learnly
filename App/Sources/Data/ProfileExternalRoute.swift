//
//  ProfileExternalRoute.swift
//  Learnly
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import CoreModels

enum ProfileExternalRoute: Hashable, Sendable {
    case catalog
    case lessonPlayer(ContinueWatching)
}
