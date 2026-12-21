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

        return CourseSummary(
            id: uuid,
            title: title,
            description: description,
            category: CourseCategory(rawValue: category),
            coverURL: APIURLResolver.optionalURL(coverUrl, baseURL: baseURL),
            lessonsCount: lessonsCount,
            totalDuration: Duration.seconds(totalDurationSec),
            createdAt: ISO8601DateParser.optionalDate(createdAt)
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

        let convertedLessons = try lessons.map { try $0.toDomain(baseURL: baseURL) }

        return CourseDetails(
            id: uuid,
            title: title,
            description: description,
            category: CourseCategory(rawValue: category),
            coverURL: APIURLResolver.optionalURL(coverUrl, baseURL: baseURL),
            createdAt: ISO8601DateParser.optionalDate(createdAt),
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

        return Lesson.Progress(
            lessonID: lessonUUID,
            position: .seconds(positionSec),
            isCompleted: completed,
            updatedAt: ISO8601DateParser.optionalDate(updatedAt)
        )
    }
}
