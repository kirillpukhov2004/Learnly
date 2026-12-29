import SwiftUI
import CoreModels

@MainActor
public protocol PlayerAssembly {
    func build(item: ContinueWatching) -> AnyView
}
