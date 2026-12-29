import CoreModels
import PlayerInterface
import SwiftUI

public struct LivePlayerAssembly: PlayerAssembly {
    public init() {}

    public func build(item: ContinueWatching) -> AnyView {
        let presenter = LessonPlayerPresenter(interactor: LessonPlayerInteractor(), router: LessonPlayerRouter())
        return AnyView(LessonPlayerView(item: item, presenter: presenter))
    }
}
