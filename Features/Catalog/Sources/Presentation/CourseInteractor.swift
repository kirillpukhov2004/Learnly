import Foundation
import CatalogInterface

struct CourseInteractor: Sendable {
    let courseID: UUID
    let repository: any CourseRepository

    func load() async throws -> CourseDetails? {
        try await repository.fetchCourseDetails(with: courseID)
    }
}
