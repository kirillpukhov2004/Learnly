//
//  CatalogExternalRoute.swift
//  Learnly
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import Foundation
import CoreModels

enum CatalogExternalRoute: Hashable, Sendable {
    case courseDetails(UUID)
    case lessonPlayer(ContinueWatching)
}
