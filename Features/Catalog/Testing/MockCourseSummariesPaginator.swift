//
//  MockCourseSummariesPaginator.swift
//  CatalogTesting
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import CatalogInterface

public actor MockCourseSummariesPaginator: CourseSummariesPaginator {
    public private(set) var nextPageCallCount = 0
    private var pages: [Result<([CourseSummary], Bool), any Error>]

    public init(
        pages: [Result<([CourseSummary], Bool), any Error>] = [
            .success((CatalogFixtures.defaultCourseSummaries, false))
        ]
    ) {
        self.pages = pages
    }

    public func setPages(_ pages: [Result<([CourseSummary], Bool), any Error>]) {
        self.pages = pages
    }

    public func nextPage() async throws -> ([CourseSummary], Bool) {
        nextPageCallCount += 1
        guard !pages.isEmpty else {
            return ([], false)
        }
        return try pages.removeFirst().get()
    }
}
