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
        var lessonID: UUID
        var position: Duration
        var isCompleted: Bool
        var updatedAt: Date?
    }
}
