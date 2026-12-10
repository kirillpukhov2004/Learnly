//
//  CatalogInteractor.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Foundation

// MARK: - CatalogInteractor

final actor CatalogInteractor {

    // MARK: Constants 

    private static let courseSummariesPageLimit = 10

    // MARK: Dependencies

    private let repository: any CourseRepositoring

    // MARK: Private Properties

    private var courseSummariesPaginator: (any CourseSummariesPaginating)?
    private var lastSelectedCategory: String?
    private var lastSearch: String?

    // MARK: - Lifecycle

    init(repository: any CourseRepositoring) {
        self.repository = repository
    }

    // MARK: - Methods

    func loadCourseSummaries(category: String?, search: String?) async throws -> ([CourseSummary], Bool) {
        let paginator = makeCourseSummariesPaginatorIfNeeded(category: category, search: search)
        return try await paginator.nextPage()
    }

    func reloadCourseSummaries() async throws -> ([CourseSummary], Bool) {
        let paginator = makeCourseSummariesPaginator(category: lastSelectedCategory, search: lastSearch)
        return try await paginator.nextPage()
    }

    // MARK: - Private Methods

    private func makeCourseSummariesPaginatorIfNeeded(
        category: String?,
        search: String?
    ) -> any CourseSummariesPaginating {
        guard let courseSummariesPaginator, lastSelectedCategory == category, lastSearch == search else {
            let paginator = makeCourseSummariesPaginator(category: category, search: search)
            lastSelectedCategory = category
            lastSearch = search
            return paginator
        }

        return courseSummariesPaginator
    }

    private func makeCourseSummariesPaginator(
        category: String?,
        search: String?
    ) -> any CourseSummariesPaginating {
        let paginator = repository.makeCourseSummariesPaginator(
            category: category,
            search: search,
            limit: CatalogInteractor.courseSummariesPageLimit
        )
        courseSummariesPaginator = paginator
        return paginator
    }
}
