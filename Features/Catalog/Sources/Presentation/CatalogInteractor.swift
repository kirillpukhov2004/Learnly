//
//  CatalogInteractor.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Foundation
import CoreModels
import CatalogInterface

// MARK: - CatalogInteractor

final actor CatalogInteractor {

    // MARK: Constants 

    private static let courseSummariesPageLimit = 10

    // MARK: Dependencies

    private let repository: any CourseRepository
    private let continueWatching: @Sendable () async throws -> [ContinueWatching]

    // MARK: Private Properties

    private var courseSummariesPaginator: (any CourseSummariesPaginator)?
    private var paginatorGeneration = 0
    private var lastSelectedCategory: String?
    private var lastSearch: String?

    // MARK: - Lifecycle

    init(
        repository: any CourseRepository,
        continueWatching: @escaping @Sendable () async throws -> [ContinueWatching] = { [] }
    ) {
        self.repository = repository
        self.continueWatching = continueWatching
    }

    func activeCourse() async throws -> CourseDetails? {
        let items = try await continueWatching()
        let latest = items.filter { !$0.isCompleted }.max {
            ($0.updatedAt ?? .distantPast) < ($1.updatedAt ?? .distantPast)
        }
        guard let latest else { return nil }
        return try await repository.fetchCourseDetails(with: latest.courseID)
    }

    // MARK: - Methods

    func reset(category: String? = nil, search: String? = nil) {
        paginatorGeneration += 1
        lastSelectedCategory = category
        lastSearch = search
        courseSummariesPaginator = repository.makeCourseSummariesPaginator(
            category: category,
            search: search,
            limit: Self.courseSummariesPageLimit
        )
    }

    func loadNextPage() async throws -> ([CourseSummary], Bool) {
        let paginator = makeCourseSummariesPaginatorIfNeeded()
        return try await paginator.nextPage()
    }

    func refreshFirstPage() async throws -> ([CourseSummary], Bool) {
        let generation = paginatorGeneration
        let paginator = repository.makeCourseSummariesPaginator(
            category: lastSelectedCategory,
            search: lastSearch,
            limit: Self.courseSummariesPageLimit
        )
        let result = try await paginator.nextPage()
        if generation == paginatorGeneration {
            courseSummariesPaginator = paginator
        }
        return result
    }

    // MARK: - Private Methods

    private func makeCourseSummariesPaginatorIfNeeded() -> any CourseSummariesPaginator {
        if let courseSummariesPaginator {
            return courseSummariesPaginator
        }
        let paginator = repository.makeCourseSummariesPaginator(
            category: lastSelectedCategory,
            search: lastSearch,
            limit: Self.courseSummariesPageLimit
        )
        courseSummariesPaginator = paginator
        return paginator
    }
}
