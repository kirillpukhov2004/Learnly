//
//  CourseSummariesPaginating.swift
//  Learnly
//
//  Created by Kirill Pukhov on 09.12.2026.
//

public protocol CourseSummariesPaginating: Sendable {
    func nextPage() async throws -> ([CourseSummary], Bool)
}
