//
//  CatalogRouting.swift
//  Learnly
//
//  Created by Kirill Pukhov on 30.11.2026.
//

import Core

@MainActor
protocol CatalogRouting: AnyObject {
    func openCourse(with id: Course.ID)
}
