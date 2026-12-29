import CoreModels
import Player
import SwiftUI

@main
struct PlayerApp: App {
    private let lesson = ContinueWatching(
        lessonID: UUID(), lessonTitle: "HLS playback", lessonPosition: 1,
        durationSeconds: 1800,
        hlsURL: URL(
            string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/"
                + "img_bipbop_adv_example_ts/master.m3u8"
        ),
        courseID: UUID(), courseTitle: "Player demo", coverURL: nil,
        positionSeconds: 15, isCompleted: false, updatedAt: nil
    )

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                LivePlayerAssembly().build(item: lesson)
            }
        }
    }
}
