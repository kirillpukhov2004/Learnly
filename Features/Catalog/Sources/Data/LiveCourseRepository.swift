//
//  LiveCourseRepository.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Foundation
import CoreModels
import NetworkingInterface
import GraphQLInterface
import GraphQLAPI
import CatalogInterface

// MARK: - CourseRepository

public final class LiveCourseRepository: CourseRepository {

    // MARK: Dependencies

    private let apiClient: any APIClient
    private let graphQLClient: any GraphQLClient

    // MARK: - Lifecycle

    public init(apiClient: any APIClient, graphQLClient: any GraphQLClient) {
        self.apiClient = apiClient
        self.graphQLClient = graphQLClient
    }

    // MARK: - Protocol Implementation

    public func fetchCourseSummariesPage(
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

    public func fetchCourseDetails(with id: UUID) async throws -> CourseDetails? {
        let courseDetailsDTO: CourseDetailDTO = try await apiClient.data(
            CoursesEndpoint.course(courseID: id.uuidString)
        )
        let courseDetails = try courseDetailsDTO.toDomain(baseURL: apiClient.baseURL)
        return courseDetails
    }

    public func updateLessonProgress(for lessonID: UUID, position: Duration, completed: Bool) async throws {
        let positionSec = Int32(clamping: max(0, position.components.seconds))
        let mutation = SaveProgressMutation(
            lessonId: lessonID.uuidString,
            positionSec: positionSec,
            completed: .some(completed)
        )
        _ = try await graphQLClient.perform(mutation)
    }

    public func makeCourseSummariesPaginator(
        category: String?,
        search: String?,
        limit: Int
    ) -> any CourseSummariesPaginator {
        return LiveCourseSummariesPaginator(repository: self, category: category, search: search, limit: limit)
    }
}
