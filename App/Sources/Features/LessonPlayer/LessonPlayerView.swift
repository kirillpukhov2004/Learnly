//
//  LessonPlayerView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import AVKit
import SwiftUI
import CoreModels

struct LessonPlayerView: View {
    let item: ContinueWatching

    @State private var player: AVPlayer?
    @State private var hasSeekedToInitialPosition = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                playerSection
                lessonDetailsSection
            }
            .padding(.bottom, 24)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Lesson \(item.lessonPosition)")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: setupPlayerIfNeeded)
        .onDisappear(perform: teardownPlayer)
    }
}

private extension LessonPlayerView {

    // MARK: - Subviews

    @ViewBuilder
    var playerSection: some View {
        if item.hlsURL != nil {
            VideoPlayer(player: player)
                .aspectRatio(16 / 9, contentMode: .fit)
                .background(.black)
        } else {
            ContentUnavailableView(
                "Video Unavailable",
                systemImage: "video.slash",
                description: Text("This lesson does not have a playable video stream yet.")
            )
            .frame(maxWidth: .infinity)
            .frame(height: 220)
            .background(Color(.secondarySystemGroupedBackground))
        }
    }

    var lessonDetailsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(item.courseTitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(item.lessonTitle)
                .font(.title3.weight(.semibold))

            HStack(spacing: 12) {
                Text("Lesson \(item.lessonPosition)")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if item.isCompleted {
                    Label("Completed", systemImage: "checkmark.circle.fill")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.green)
                } else if item.positionSeconds > 0 {
                    Label(
                        "Resumed from \(formattedTime(item.positionSeconds))",
                        systemImage: "play.circle"
                    )
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.accentColor)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
    }

    // MARK: - Player Lifecycle

    func setupPlayerIfNeeded() {
        guard let hlsURL = item.hlsURL else { return }
        let avPlayer = player ?? AVPlayer(url: hlsURL)
        player = avPlayer

        if !item.isCompleted, item.positionSeconds > 0, !hasSeekedToInitialPosition {
            hasSeekedToInitialPosition = true
            let targetTime = CMTime(seconds: Double(item.positionSeconds), preferredTimescale: 600)
            avPlayer.seek(to: targetTime) { _ in
                Task { @MainActor in
                    guard player === avPlayer else { return }
                    avPlayer.play()
                }
            }
        } else {
            avPlayer.play()
        }
    }

    func teardownPlayer() {
        player?.pause()
        player?.replaceCurrentItem(with: nil)
        player = nil
    }

    // MARK: - Helpers

    func formattedTime(_ seconds: Int) -> String {
        let clamped = max(0, seconds)
        let minutes = clamped / 60
        let remainingSeconds = clamped % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }
}
