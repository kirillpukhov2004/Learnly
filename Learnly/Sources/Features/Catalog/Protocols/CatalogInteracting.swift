//
//  CatalogInteracting.swift
//  Learnly
//
//  Created by Kirill Pukhov on 30.11.2026.
//

import Core

protocol CatalogInteracting: Sendable {
    func loadCourses() async throws -> [Course]
}
