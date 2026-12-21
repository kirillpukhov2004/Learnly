//
//  CourseRepository.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import Foundation
import CoreModels

public protocol CourseRepository: Sendable {
    func fetchCourseSummariesPage(
        category: String?,
        search: String?,
        limit: Int,
        cursor: String?
    ) async throws -> Page<CourseSummary>
    func fetchCourseDetails(with id: UUID) async throws -> CourseDetails?
    func updateLessonProgress(for lessonID: UUID, position: Duration, completed: Bool) async throws
    func makeCourseSummariesPaginator(category: String?, search: String?, limit: Int) -> any CourseSummariesPaginator
}
