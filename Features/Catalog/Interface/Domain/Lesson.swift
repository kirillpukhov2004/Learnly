//
//  Lesson.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Foundation

public struct Lesson: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let courseID: UUID
    public var title: String
    public var position: Int
    public var duration: Duration
    public var hlsURL: URL
    public var progress: Progress?

    public init(
        id: UUID,
        courseID: UUID,
        title: String,
        position: Int,
        duration: Duration,
        hlsURL: URL,
        progress: Progress?
    ) {
        self.id = id
        self.courseID = courseID
        self.title = title
        self.position = position
        self.duration = duration
        self.hlsURL = hlsURL
        self.progress = progress
    }
}

extension Lesson {
    public struct Progress: Codable, Hashable, Sendable {
        public let lessonID: UUID
        public var position: Duration
        public var isCompleted: Bool
        public var updatedAt: Date?

        public init(lessonID: UUID, position: Duration, isCompleted: Bool, updatedAt: Date? = nil) {
            self.lessonID = lessonID
            self.position = position
            self.isCompleted = isCompleted
            self.updatedAt = updatedAt
        }
    }
}
