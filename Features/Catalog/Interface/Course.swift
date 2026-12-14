//
//  Course.swift
//  Learnly
//
//  Created by Kirill Pukhov on 09.12.2026.
//

import Foundation

public struct CourseCategory: RawRepresentable, Codable, Hashable, Sendable {
    public var rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }
}

public struct CourseSummary: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let title: String
    public let description: String
    public let category: CourseCategory
    public let coverURL: URL?
    public let lessonsCount: Int
    public let totalDuration: Duration
    public let createdAt: Date?

    public init(
        id: UUID,
        title: String,
        description: String,
        category: CourseCategory,
        coverURL: URL?,
        lessonsCount: Int,
        totalDuration: Duration,
        createdAt: Date?
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.category = category
        self.coverURL = coverURL
        self.lessonsCount = lessonsCount
        self.totalDuration = totalDuration
        self.createdAt = createdAt
    }
}

public struct CourseDetails: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let title: String
    public let description: String
    public let category: CourseCategory
    public let coverURL: URL?
    public let createdAt: Date?
    public let lessons: [Lesson]

    public var lessonsCount: Int { lessons.count }
    public var totalDuration: Duration {
        lessons.reduce(.zero) { $0 + $1.duration }
    }

    public init(
        id: UUID,
        title: String,
        description: String,
        category: CourseCategory,
        coverURL: URL?,
        createdAt: Date?,
        lessons: [Lesson]
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.category = category
        self.coverURL = coverURL
        self.createdAt = createdAt
        self.lessons = lessons
    }
}
