//
//  LiveCourseSummariesPaginator.swift
//  Learnly
//
//  Created by Kirill Pukhov on 09.12.2026.
//

import Foundation
import CoreModels
import CatalogInterface

actor LiveCourseSummariesPaginator: CourseSummariesPaginator {
    private let repository: any CourseRepository
    private let category: String?
    private let search: String?
    private let limit: Int

    private var nextCursor: String?
    private var hasLoadedFirstPage = false

    private var fetchTask: Task<([CourseSummary], Bool), any Error>?

    init(repository: any CourseRepository, category: String?, search: String?, limit: Int) {
        self.repository = repository
        self.category = category
        self.search = search
        self.limit = limit
    }

    func nextPage() async throws -> ([CourseSummary], Bool) {
        if let fetchTask { return try await fetchTask.value }

        if hasLoadedFirstPage, nextCursor == nil {
            return ([], false)
        }

        let task = Task {
            let page = try await repository.fetchCourseSummariesPage(
                category: category,
                search: search,
                limit: limit,
                cursor: nextCursor
            )

            return processPage(page)
        }
        fetchTask = task
        defer {
            fetchTask = nil
        }

        return try await withTaskCancellationHandler {
            try await task.value
        } onCancel: {
            task.cancel()
        }
    }

    private func processPage(_ page: Page<CourseSummary>) -> ([CourseSummary], Bool) {
        hasLoadedFirstPage = true
        nextCursor = page.nextCursor
        return (page.items, nextCursor != nil)
    }
}
