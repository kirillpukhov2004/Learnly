//
//  CourseDTO.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Foundation
import CoreModels
import CatalogInterface

public struct CourseSummaryDTO: Decodable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let description: String
    public let category: String
    public let coverUrl: String?
    public let lessonsCount: Int
    public let totalDurationSec: Int
    public let createdAt: String?
}

extension CourseSummaryDTO {
    func toDomain(baseURL: URL) throws -> CourseSummary {
        guard let uuid = UUID(uuidString: id) else { throw DTOMappingError.invalidData(key: "id", value: id) }

        var coverURL: URL?
        if let trimmed = coverUrl?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty {
            guard let resolved = APIURLResolver.resolve(trimmed, baseURL: baseURL) else {
                throw DTOMappingError.invalidData(key: "coverUrl", value: trimmed)
            }
            coverURL = resolved
        }

        var createdAtDate: Date?
        if let createdAt {
            createdAtDate = ISO8601DateParser.parse(createdAt)
            guard createdAtDate != nil else { throw DTOMappingError.invalidData(key: "createdAt", value: createdAt) }
        }

        return CourseSummary(
            id: uuid,
            title: title,
            description: description,
            category: CourseCategory(rawValue: category),
            coverURL: coverURL,
            lessonsCount: lessonsCount,
            totalDuration: Duration.seconds(totalDurationSec),
            createdAt: createdAtDate,
        )
    }
}

public struct CourseDetailDTO: Decodable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let description: String
    public let category: String
    public let coverUrl: String?
    public let createdAt: String?
    public let lessons: [LessonDTO]
}

extension CourseDetailDTO {
    func toDomain(baseURL: URL) throws -> CourseDetails {
        guard let uuid = UUID(uuidString: id) else { throw DTOMappingError.invalidData(key: "id", value: id) }

        var coverURL: URL?
        if let coverUrl {
            coverURL = APIURLResolver.resolve(coverUrl, baseURL: baseURL)
            guard coverURL != nil else { throw DTOMappingError.invalidData(key: "coverUrl", value: coverUrl) }
        }

        var createdAtDate: Date?
        if let createdAt {
            createdAtDate = ISO8601DateParser.parse(createdAt)
            guard createdAtDate != nil else { throw DTOMappingError.invalidData(key: "createdAt", value: createdAt) }
        }

        let convertedLessons = try lessons.map { try $0.toDomain(baseURL: baseURL) }

        return CourseDetails(
            id: uuid,
            title: title,
            description: description,
            category: CourseCategory(rawValue: category),
            coverURL: coverURL,
            createdAt: createdAtDate,
            lessons: convertedLessons
        )
    }
}

public struct LessonDTO: Decodable, Identifiable, Sendable {
    public let id: String
    public let courseId: String
    public let title: String
    public let position: Int
    public let durationSec: Int
    public let hlsUrl: String
    public let progress: LessonProgressDTO?
}

public struct LessonProgressDTO: Decodable, Sendable {
    public let lessonId: String
    public let positionSec: Int
    public let completed: Bool
    public let updatedAt: String?
}

extension LessonDTO {
    func toDomain(baseURL: URL) throws -> Lesson {
        guard let uuid = UUID(uuidString: id) else {
            throw DTOMappingError.invalidData(key: "id", value: id)
        }
        guard let courseUUID = UUID(uuidString: courseId) else {
            throw DTOMappingError.invalidData(key: "courseId", value: courseId)
        }
        guard let hlsURL = APIURLResolver.resolve(hlsUrl, baseURL: baseURL) else {
            throw DTOMappingError.invalidData(key: "hlsUrl", value: hlsUrl)
        }

        return Lesson(
            id: uuid,
            courseID: courseUUID,
            title: title,
            position: position,
            duration: .seconds(durationSec),
            hlsURL: hlsURL,
            progress: try progress?.toDomain()
        )
    }
}

extension LessonProgressDTO {
    func toDomain() throws -> Lesson.Progress {
        guard let lessonUUID = UUID(uuidString: lessonId) else {
            throw DTOMappingError.invalidData(key: "lessonId", value: lessonId)
        }

        let updatedAtDate: Date?
        if let updatedAt {
            guard let parsed = ISO8601DateParser.parse(updatedAt) else {
                throw DTOMappingError.invalidData(key: "updatedAt", value: updatedAt)
            }
            updatedAtDate = parsed
        } else {
            updatedAtDate = nil
        }

        return Lesson.Progress(
            lessonID: lessonUUID,
            position: .seconds(positionSec),
            isCompleted: completed,
            updatedAt: updatedAtDate
        )
    }
}
