import SwiftUI
import CatalogInterface

@MainActor
struct CourseAssembly {
    let repository: any CourseRepository
    let externalRouter: any CatalogExternalRouter

    func build(courseID: UUID, catalog: CatalogPresenter) -> CourseView {
        let presenter = CoursePresenter(
            interactor: CourseInteractor(courseID: courseID, repository: repository),
            router: CourseRouter(externalRouter: externalRouter),
            onProgress: { [weak catalog] completed, inProgress in
                catalog?.recordProgress(for: courseID, completed: completed, inProgress: inProgress)
            }
        )
        return CourseView(presenter: presenter)
    }
}
