//
//  MockCourseRepository.swift
//  CatalogTesting
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import Foundation
import CoreModels
import CatalogInterface

public actor MockCourseRepository: CourseRepository {
    public struct UpdateLessonProgressCall: Equatable, Sendable {
        public let lessonID: UUID
        public let position: Duration
        public let completed: Bool

        public init(lessonID: UUID, position: Duration, completed: Bool) {
            self.lessonID = lessonID
            self.position = position
            self.completed = completed
        }
    }

    public private(set) var updateLessonProgressCalls: [UpdateLessonProgressCall] = []

    private var fetchCourseSummariesPageResult: Result<Page<CourseSummary>, any Error>
    private var fetchCourseDetailsResult: Result<CourseDetails?, any Error>
    private var updateLessonProgressError: (any Error)?
    private let paginatorFactory: @Sendable (String?, String?, Int) -> any CourseSummariesPaginator

    public init(
        fetchCourseSummariesPageResult: Result<Page<CourseSummary>, any Error> = .success(
            Page(items: CatalogFixtures.defaultCourseSummaries, nextCursor: nil)
        ),
        fetchCourseDetailsResult: Result<CourseDetails?, any Error> = .success(
            CatalogFixtures.defaultCourseDetails
        ),
        updateLessonProgressError: (any Error)? = nil,
        paginatorFactory: @escaping @Sendable (String?, String?, Int) -> any CourseSummariesPaginator = { _, _, _ in
            MockCourseSummariesPaginator()
        }
    ) {
        self.fetchCourseSummariesPageResult = fetchCourseSummariesPageResult
        self.fetchCourseDetailsResult = fetchCourseDetailsResult
        self.updateLessonProgressError = updateLessonProgressError
        self.paginatorFactory = paginatorFactory
    }

    public func setFetchCourseSummariesPageResult(_ result: Result<Page<CourseSummary>, any Error>) {
        fetchCourseSummariesPageResult = result
    }

    public func setFetchCourseDetailsResult(_ result: Result<CourseDetails?, any Error>) {
        fetchCourseDetailsResult = result
    }

    public func setUpdateLessonProgressError(_ error: (any Error)?) {
        updateLessonProgressError = error
    }

    public func fetchCourseSummariesPage(
        category: String?,
        search: String?,
        limit: Int,
        cursor: String?
    ) async throws -> Page<CourseSummary> {
        try fetchCourseSummariesPageResult.get()
    }

    public func fetchCourseDetails(with id: UUID) async throws -> CourseDetails? {
        try fetchCourseDetailsResult.get()
    }

    public func updateLessonProgress(for lessonID: UUID, position: Duration, completed: Bool) async throws {
        updateLessonProgressCalls.append(
            UpdateLessonProgressCall(lessonID: lessonID, position: position, completed: completed)
        )
        if let updateLessonProgressError {
            throw updateLessonProgressError
        }
    }

    public nonisolated func makeCourseSummariesPaginator(
        category: String?,
        search: String?,
        limit: Int
    ) -> any CourseSummariesPaginator {
        paginatorFactory(category, search, limit)
    }
}
