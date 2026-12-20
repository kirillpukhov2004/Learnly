//
//  CourseDTO.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Foundation
import CoreModels
import CatalogInterface

struct CourseSummaryDTO: Decodable, Identifiable, Sendable {
    let id: String
    let title: String
    let description: String
    let category: String
    let coverUrl: String?
    let lessonsCount: Int
    let totalDurationSec: Int
    let createdAt: String?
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

struct CourseDetailDTO: Decodable, Identifiable, Sendable {
    let id: String
    let title: String
    let description: String
    let category: String
    let coverUrl: String?
    let createdAt: String?
    let lessons: [LessonDTO]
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

struct LessonDTO: Decodable, Identifiable, Sendable {
    let id: String
    let courseId: String
    let title: String
    let position: Int
    let durationSec: Int
    let hlsUrl: String
    let progress: LessonProgressDTO?
}

struct LessonProgressDTO: Decodable, Sendable {
    let lessonId: String
    let positionSec: Int
    let completed: Bool
    let updatedAt: String?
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
