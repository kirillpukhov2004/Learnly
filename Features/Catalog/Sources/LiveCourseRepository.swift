//
//  LiveCourseRepository.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Foundation
import CoreModels
import NetworkingInterface
import CatalogInterface

// MARK: - CourseRepository

final class LiveCourseRepository: CourseRepository {

    // MARK: Dependencies

    private let apiClient: any APIClient

    // MARK: - Lifecycle

    init(apiClient: any APIClient) {
        self.apiClient = apiClient
    }

    // MARK: - Protocol Implementation

    func fetchCourseSummariesPage(
        category: String?,
        search: String?,
        limit: Int,
        cursor: String?
    ) async throws -> Page<CourseSummary> {
        let dto = CoursesRequestDTO(category: category, search: search, limit: limit, cursor: cursor)
        let pageDTO: PageDTO<CourseSummaryDTO> = try await apiClient.data(CoursesEndpoint.courses(dto))
        return Page(
            items: pageDTO.items.compactMap { dto -> CourseSummary? in
                do {
                    return try dto.toDomain(baseURL: apiClient.baseURL)
                } catch {
                    print(error.localizedDescription)
                    return nil
                }
            },
            nextCursor: pageDTO.nextCursor
        )
    }

    func fetchCourseDetails(with id: UUID) async throws -> CourseDetails? {
        let courseDetailsDTO: CourseDetailDTO = try await apiClient.data(
            CoursesEndpoint.course(courseID: id.uuidString)
        )
        let courseDetails = try courseDetailsDTO.toDomain(baseURL: apiClient.baseURL)
        return courseDetails
    }

    func updateLessonProgress(for lessonID: UUID, position: Duration, completed: Bool) async throws {
        let positionSec = Int(position.formatted(.time(pattern: .minuteSecond))) ?? 0
        let dto = UpdateLessonProgressRequestDTO(positionSec: positionSec, completed: completed)
        return try await apiClient.data(CoursesEndpoint.updateLessonProgress(lessonID: lessonID.uuidString, dto))
    }

    func makeCourseSummariesPaginator(category: String?, search: String?, limit: Int) -> any CourseSummariesPaginator {
        return LiveCourseSummariesPaginator(repository: self, category: category, search: search, limit: limit)
    }
}
