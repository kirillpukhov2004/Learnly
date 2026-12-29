import SwiftUI
import CatalogInterface
import CoreModels

struct CourseView: View {
    @State private var presenter: CoursePresenter
    @State private var retryCount = 0

    init(presenter: CoursePresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        Group {
            switch presenter.state {
            case .loading:
                ProgressView("Loading course…")
            case .empty:
                ContentUnavailableView("No Lessons Available", systemImage: "books.vertical")
            case .error:
                ContentUnavailableView {
                    Label("Couldn’t Load Course", systemImage: "exclamationmark.triangle")
                } actions: {
                    Button("Try Again") { retryCount += 1 }
                        .buttonStyle(.borderedProminent)
                }
            case .loaded(let course, let lessons):
                content(course, lessons: lessons)
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .toolbar(.visible, for: .navigationBar)
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Course")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: retryCount) {
            await presenter.load()
        }
    }

    @ViewBuilder
    private func content(_ course: CourseDetails, lessons: [ContinueWatching]) -> some View {
        let started = presenter.hasStarted
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if started {
                    CourseBanner(
                        eyebrow: course.category.rawValue,
                        title: course.title,
                        subtitle: course.totalDuration.formatted(.units(allowed: [.hours, .minutes], width: .narrow)),
                        count: lessons.count,
                        completed: presenter.completedCount,
                        showArrow: false
                    )
                } else {
                    CourseHeader(course: course)
                    CourseProgress()
                }
                VStack(alignment: .leading, spacing: 5) {
                    Text("About this course").font(.headline)
                    Text(course.description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineSpacing(2)
                }
                outline(lessons, started: started)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 8)
        }
        .navigationTitle(started ? "" : "Course")
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if presenter.nextLesson != nil {
                Button(action: presenter.continueCourse) {
                    Text(started ? "Continue" : "Start lesson 1")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(Color.blue, in: .rect(cornerRadius: 14))
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 10)
                .background(Color(.systemGroupedBackground))
                .overlay(alignment: .top) { Divider() }
            }
        }
    }

    private func outline(_ lessons: [ContinueWatching], started: Bool) -> some View {
        LazyVStack(spacing: started ? 0 : 8) {
            HStack {
                Text(started ? "Course outline" : "Lessons").font(.title2.bold())
                Spacer()
                if !started {
                    Text(lessons.count, format: .number).font(.subheadline).foregroundStyle(.secondary)
                }
            }
            .padding(.bottom, started ? 12 : 0)
            VStack(spacing: started ? 0 : 8) {
                ForEach(Array(lessons.enumerated()), id: \.element.id) { index, lesson in
                    if started && index > 0 { Divider().padding(.horizontal, 14) }
                    Button {
                        presenter.select(lesson)
                    } label: {
                        LessonRow(number: index + 1, lesson: lesson, started: started,
                                  upNext: presenter.nextLesson?.id == lesson.id)
                    }
                    .buttonStyle(.plain)
                }
            }
            .background {
                if started { Color(.secondarySystemGroupedBackground) }
            }
            .clipShape(.rect(cornerRadius: 16))
        }
    }

}
