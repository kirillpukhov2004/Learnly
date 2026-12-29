//
//  LessonPlayerView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import SwiftUI
import CoreModels

struct LessonPlayerView: View {
    let item: ContinueWatching

    @State private var presenter = LessonPlayerPresenter()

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
        .onAppear { presenter.start(item) }
        .onDisappear { presenter.stop() }
    }
}

private extension LessonPlayerView {

    // MARK: - Subviews

    @ViewBuilder
    var playerSection: some View {
        if item.hlsURL != nil {
            LessonVideoSurface(player: presenter.player)
                .aspectRatio(16 / 9, contentMode: .fit)
                .background(.black)
                .overlay {
                    if presenter.hasFailed {
                        VStack(spacing: 12) {
                            Text("Couldn’t play this lesson.")
                            Button("Try Again") { presenter.retry(item) }
                                .buttonStyle(.borderedProminent)
                        }
                        .foregroundStyle(.white)
                    } else {
                        LessonControls(presenter: presenter)
                    }
                }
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

    // MARK: - Helpers

    func formattedTime(_ seconds: Int) -> String {
        let clamped = max(0, seconds)
        let minutes = clamped / 60
        let remainingSeconds = clamped % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }
}
