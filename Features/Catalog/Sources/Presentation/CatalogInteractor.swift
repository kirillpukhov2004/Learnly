//
//  CatalogInteractor.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Foundation
import CatalogInterface

// MARK: - CatalogInteractor

final actor CatalogInteractor {

    // MARK: Constants 

    private static let courseSummariesPageLimit = 10

    // MARK: Dependencies

    private let repository: any CourseRepository

    // MARK: Private Properties

    private var courseSummariesPaginator: (any CourseSummariesPaginator)?
    private var paginatorGeneration = 0
    private var lastSelectedCategory: String?
    private var lastSearch: String?

    // MARK: - Lifecycle

    init(repository: any CourseRepository) {
        self.repository = repository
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
