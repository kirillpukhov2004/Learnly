//
//  CoursesRequestDTOs.swift
//  Learnly
//
//  Created by Kirill Pukhov on 09.12.2026.
//

import Foundation

struct UpdateLessonProgressRequestDTO: Encodable, Sendable {
    let positionSec: Int
    let completed: Bool
}

struct CoursesRequestDTO: Encodable, Sendable {
    let category: String?
    let search: String?
    let limit: Int
    let cursor: String?
}
