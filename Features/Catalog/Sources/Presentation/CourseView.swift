import SwiftUI
import CatalogInterface
import CoreModels

public struct CourseView: View {
    @State private var presenter: CoursePresenter
    @State private var retryCount = 0

    public init(courseID: UUID, repository: any CourseRepository, router: any CatalogExternalRouter) {
        _presenter = State(initialValue: CoursePresenter(courseID: courseID, repository: repository, router: router))
    }

    public var body: some View {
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
        .navigationTitle("Course")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: retryCount) { await presenter.load() }
    }

    private func content(_ course: CourseDetails, lessons: [ContinueWatching]) -> some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    if let url = course.coverURL {
                        AsyncImage(url: url) { image in
                            image.resizable().scaledToFit().clipShape(.rect(cornerRadius: 12))
                        } placeholder: {
                            EmptyView()
                        }
                    }
                    Text(course.title).font(.title2.bold())
                    Text(course.description).foregroundStyle(.secondary)
                }
                .padding(.vertical, 8)
            }

            Section("Lessons") {
                ForEach(lessons) { lesson in
                    Button {
                        presenter.select(lesson)
                    } label: {
                        LessonRow(lesson: lesson)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            if presenter.nextLesson != nil {
                Button(action: presenter.continueCourse) {
                    Text("Continue").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding()
                .background(.bar)
            } else {
                Label("Course Completed", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .padding()
            }
        }
    }
}

private struct LessonRow: View {
    let lesson: ContinueWatching

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: lesson.isCompleted ? "checkmark.circle.fill" : "play.circle")
                .font(.title2)
                .foregroundStyle(lesson.isCompleted ? Color.green : Color.accentColor)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text(lesson.lessonTitle).font(.headline)
                ProgressView(value: lesson.progress)
                    .accessibilityHidden(true)
                if lesson.isCompleted {
                    Text("Completed").font(.caption).foregroundStyle(.secondary)
                } else {
                    Text(lesson.progress, format: .percent.precision(.fractionLength(0)))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
