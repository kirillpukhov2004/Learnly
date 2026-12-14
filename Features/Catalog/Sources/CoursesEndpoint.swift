//
//  CoursesEndpoint.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import Foundation
import NetworkingInterface

enum CoursesEndpoint: Endpoint {
    case courses(CoursesRequestDTO)
    case course(courseID: String)
    case updateLessonProgress(lessonID: String, UpdateLessonProgressRequestDTO)

    var path: String {
        switch self {
        case .courses:
            return "api/v1/courses"
        case .course(let courseID):
            return "api/v1/courses/\(courseID)"
        case .updateLessonProgress(let lessonID, _):
            return "api/v1/lessons/\(lessonID)/progress"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .courses, .course:
            return .get
        case .updateLessonProgress:
            return .put
        }
    }

    var requiresAuth: Bool {
        return true
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .courses(let dto):
            var items: [URLQueryItem] = [URLQueryItem(name: "limit", value: String(dto.limit))]
            if let category = dto.category, !category.isEmpty {
                items.append(URLQueryItem(name: "category", value: category))
            }
            if let search = dto.search, !search.isEmpty { items.append(URLQueryItem(name: "search", value: search)) }
            if let cursor = dto.cursor, !cursor.isEmpty { items.append(URLQueryItem(name: "cursor", value: cursor)) }
            return items
        case .course, .updateLessonProgress:
            return []
        }
    }

    var body: RequestBody? {
        switch self {
        case .courses, .course:
            return nil
        case .updateLessonProgress(_, let dto):
            return .json(parameters: dto)
        }
    }
}
