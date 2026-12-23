import AVFoundation
import SwiftUI

struct LessonVideoSurface: UIViewRepresentable {
    let player: AVPlayer

    final class VideoView: UIView {
        override static var layerClass: AnyClass { AVPlayerLayer.self }
    }

    func makeUIView(context: Context) -> VideoView {
        VideoView()
    }

    func updateUIView(_ view: VideoView, context: Context) {
        (view.layer as? AVPlayerLayer)?.player = player
    }
}
