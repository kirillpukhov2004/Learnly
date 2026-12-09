//
//  ContinueWatching.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import Foundation

public struct ContinueWatching: Identifiable, Hashable, Sendable {
    // MARK: - Properties

    public var id: UUID { lessonID }

    public let lessonID: UUID
    public let lessonTitle: String
    public let lessonPosition: Int
    public let durationSeconds: Int
    public let hlsURL: URL?
    public let courseID: UUID
    public let courseTitle: String
    public let coverURL: URL?
    public let positionSeconds: Int
    public let isCompleted: Bool
    public let updatedAt: Date?

    // MARK: - Computed Properties

    public var progress: Double {
        if isCompleted { return 1 }
        guard durationSeconds > 0 else { return 0 }
        return min(max(Double(positionSeconds) / Double(durationSeconds), 0), 1)
    }

    // MARK: - Lifecycle

    public init(
        lessonID: UUID,
        lessonTitle: String,
        lessonPosition: Int,
        durationSeconds: Int,
        hlsURL: URL?,
        courseID: UUID,
        courseTitle: String,
        coverURL: URL?,
        positionSeconds: Int,
        isCompleted: Bool,
        updatedAt: Date? = nil
    ) {
        self.lessonID = lessonID
        self.lessonTitle = lessonTitle
        self.lessonPosition = lessonPosition
        self.durationSeconds = durationSeconds
        self.hlsURL = hlsURL
        self.courseID = courseID
        self.courseTitle = courseTitle
        self.coverURL = coverURL
        self.positionSeconds = positionSeconds
        self.isCompleted = isCompleted
        self.updatedAt = updatedAt
    }
}
