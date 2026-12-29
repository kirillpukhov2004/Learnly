import Foundation
import Testing
@testable import Catalog
import CatalogInterface
import CatalogTesting
import CoreModels

@MainActor
struct CoursePresenterTests {
    private let repository = MockCourseRepository()
    private let router = MockCatalogExternalRouter()

    private func makePresenter(onProgress: @escaping (Int, Bool) -> Void = { _, _ in }) -> CoursePresenter {
        CoursePresenter(
            interactor: CourseInteractor(courseID: CatalogFixtures.defaultCourseDetails.id, repository: repository),
            router: CourseRouter(externalRouter: router),
            onProgress: onProgress
        )
    }

    @Test
    func missingCourseAndEmptyLessons() async {
        let presenter = makePresenter()
        #expect(presenter.state == .loading)
        await repository.setFetchCourseDetailsResult(.success(nil))
        await presenter.load()
        #expect(presenter.state == .empty)
        await repository.setFetchCourseDetailsResult(.success(CatalogFixtures.courseDetails(lessons: [])))
        await presenter.load()
        #expect(presenter.state == .empty)
    }

    @Test
    func refreshFailureKeepsLoadedCourse() async {
        let presenter = makePresenter()
        await repository.setFetchCourseDetailsResult(.success(CatalogFixtures.defaultCourseDetails))
        await presenter.load()
        let content = presenter.state
        await repository.setFetchCourseDetailsResult(.failure(URLError(.notConnectedToInternet)))
        await presenter.load()
        #expect(presenter.state == content)
        #expect(presenter.nextLesson != nil)
    }

    @Test
    func retryAfterFailure() async {
        let presenter = makePresenter()
        await repository.setFetchCourseDetailsResult(.failure(URLError(.timedOut)))
        await presenter.load()
        #expect(presenter.state == .error)
        await repository.setFetchCourseDetailsResult(.success(CatalogFixtures.defaultCourseDetails))
        await presenter.load()
        #expect(presenter.nextLesson?.progress == 0)
    }

    @Test
    func continueResumesFirstIncompleteLessonInCourseOrder() async throws {
        var completed: Int?
        var active: Bool?
        let presenter = makePresenter {
            completed = $0
            active = $1
        }
        var first = CatalogFixtures.lesson()
        first.progress = .init(lessonID: first.id, position: .zero, isCompleted: true)
        var second = CatalogFixtures.lesson(id: UUID(), position: 2, duration: .seconds(60))
        second.progress = .init(lessonID: second.id, position: .seconds(30), isCompleted: false)
        let third = CatalogFixtures.lesson(id: UUID(), position: 3)
        let course = CatalogFixtures.courseDetails(lessons: [third, first, second])
        await repository.setFetchCourseDetailsResult(.success(course))
        await presenter.load()
        guard case .loaded(_, let lessons) = presenter.state else {
            Issue.record("Expected course content")
            return
        }
        #expect(completed == 1)
        #expect(active == true)
        #expect(presenter.hasStarted)
        #expect(lessons.map(\.progress) == [1, 0.5, 0])
        presenter.continueCourse()
        let item = try #require(router.openedLessons.first)
        #expect(item.lessonID == second.id)
        #expect(item.positionSeconds == 30)
        #expect(item.hlsURL == second.hlsURL)
        presenter.select(try #require(lessons.last))
        #expect(router.openedLessons.last?.lessonID == third.id)
    }

    @Test
    func completedCourseDoesNotNavigate() async {
        let presenter = makePresenter()
        var lesson = CatalogFixtures.lesson()
        lesson.progress = .init(lessonID: lesson.id, position: lesson.duration, isCompleted: true)
        await repository.setFetchCourseDetailsResult(.success(CatalogFixtures.courseDetails(lessons: [lesson])))
        await presenter.load()
        #expect(presenter.nextLesson == nil)
        presenter.continueCourse()
        #expect(router.openedLessons.isEmpty)
    }
}
