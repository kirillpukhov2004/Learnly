//
//  ContinueWatchingDTO.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import Foundation

public struct ContinueWatchingDTO: Decodable, Sendable {
    public let lessonId: String
    public let lessonTitle: String
    public let lessonPosition: Int
    public let durationSec: Int
    public let hlsUrl: String?
    public let courseId: String
    public let courseTitle: String
    public let coverUrl: String?
    public let positionSec: Int
    public let completed: Bool
    public let updatedAt: String?
}

// MARK: - Domain Mapping

extension ContinueWatchingDTO {
    func toDomain(baseURL: URL = APIConfiguration.baseURL) throws -> ContinueWatching {
        guard let lessonUUID = UUID(uuidString: lessonId) else {
            throw DTOMappingError.invalidData(key: "lessonId", value: lessonId)
        }
        guard let courseUUID = UUID(uuidString: courseId) else {
            throw DTOMappingError.invalidData(key: "courseId", value: courseId)
        }

        let parsedUpdatedAt: Date?
        if let updatedAt {
            guard let date = ISO8601DateParser.parse(updatedAt) else {
                throw DTOMappingError.invalidData(key: "updatedAt", value: updatedAt)
            }
            parsedUpdatedAt = date
        } else {
            parsedUpdatedAt = nil
        }

        return ContinueWatching(
            lessonID: lessonUUID,
            lessonTitle: lessonTitle,
            lessonPosition: lessonPosition,
            durationSeconds: durationSec,
            hlsURL: APIURLResolver.resolve(hlsUrl, baseURL: baseURL),
            courseID: courseUUID,
            courseTitle: courseTitle,
            coverURL: APIURLResolver.resolve(coverUrl, baseURL: baseURL),
            positionSeconds: positionSec,
            isCompleted: completed,
            updatedAt: parsedUpdatedAt
        )
    }
}
