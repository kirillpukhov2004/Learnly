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

    @State private var presenter: LessonPlayerPresenter

    init(item: ContinueWatching, presenter: LessonPlayerPresenter) {
        self.item = item
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        @Bindable var router = presenter.router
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
        .onDisappear {
            if !router.isFullScreen { presenter.stop() }
        }
        .fullScreenCover(isPresented: $router.isFullScreen) {
            video
                .background(Color.black.ignoresSafeArea())
                .statusBarHidden()
                .accessibilityAction(.escape) { router.isFullScreen = false }
        }
    }
}

private extension LessonPlayerView {

    // MARK: - Subviews

    @ViewBuilder
    var playerSection: some View {
        if item.hlsURL != nil {
            Color.black
                .aspectRatio(16 / 9, contentMode: .fit)
                .overlay {
                    if !presenter.router.isFullScreen { video }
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

    var video: some View {
        LessonVideoSurface(player: presenter.player)
            .background(.black)
            .overlay {
                if presenter.hasFailed {
                    VStack(spacing: 12) {
                        Text("Couldn’t play this lesson.")
                        Button("Try Again") { presenter.retry(item) }
                            .buttonStyle(.borderedProminent)
                        if presenter.router.isFullScreen {
                            Button("Exit full screen") { presenter.router.isFullScreen = false }
                        }
                    }
                    .foregroundStyle(.white)
                } else {
                    LessonControls(presenter: presenter)
                }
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
