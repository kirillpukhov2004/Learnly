//
//  CoursesRequestDTOs.swift
//  Learnly
//
//  Created by Kirill Pukhov on 09.12.2026.
//

import Foundation

public struct UpdateLessonProgressRequestDTO: Encodable, Sendable {
    public let positionSec: Int
    public let completed: Bool

    public init(positionSec: Int, completed: Bool) {
        self.positionSec = positionSec
        self.completed = completed
    }
}

public struct CoursesRequestDTO: Encodable, Sendable {
    public let category: String?
    public let search: String?
    public let limit: Int
    public let cursor: String?
}
