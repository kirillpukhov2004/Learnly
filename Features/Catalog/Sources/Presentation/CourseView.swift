import SwiftUI
import CatalogInterface
import CoreModels

public struct CourseView: View {
    @State private var presenter: CoursePresenter
    @Environment(CatalogProgress.self) private var catalogProgress: CatalogProgress?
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
        .toolbar(.hidden, for: .tabBar)
        .toolbar(.visible, for: .navigationBar)
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Course")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: retryCount) {
            await presenter.load()
            if case .loaded(let course, let lessons) = presenter.state {
                catalogProgress?.record(course.id, lessons: lessons)
            }
        }
    }

    private func content(_ course: CourseDetails, lessons: [ContinueWatching]) -> some View {
        let completed = lessons.filter(\.isCompleted).count
        let started = lessons.contains { $0.progress > 0 }
        return ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if started {
                    CourseBanner(
                        eyebrow: course.category.rawValue,
                        title: course.title,
                        subtitle: course.totalDuration.formatted(.units(allowed: [.hours, .minutes], width: .narrow)),
                        count: lessons.count,
                        completed: completed,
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

private struct CourseHeader: View {
    let course: CourseDetails

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Color.clear
                .frame(maxWidth: .infinity)
                .frame(height: 124)
                .background {
                    AsyncImage(url: course.coverURL) { phase in
                        if let image = phase.image {
                            image.resizable().scaledToFill()
                        } else {
                            bookCover
                        }
                    }
                }
                .clipShape(.rect(cornerRadius: 18))
                .accessibilityHidden(true)
                .padding(.bottom, 10)
            Text(course.category.rawValue)
                .textCase(.uppercase)
                .font(.caption.weight(.medium))
                .foregroundStyle(.blue)
            Text(course.title).font(.title.bold())
            HStack(spacing: 8) {
                Text("^[\(course.lessonsCount) lesson](inflect: true)")
                Text("·")
                Text(course.totalDuration, format: .units(allowed: [.hours, .minutes], width: .narrow))
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
    }

    private var bookCover: some View {
        LinearGradient(
            colors: [Color(red: 0.06, green: 0.15, blue: 0.28), Color(red: 0.13, green: 0.28, blue: 0.51)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(alignment: .trailing) {
            ZStack {
                ForEach([154, 184, 214], id: \.self) { size in
                    Circle().stroke(.white.opacity(0.14)).frame(width: CGFloat(size), height: CGFloat(size))
                }
            }
            .offset(x: 48, y: -20)
        }
        .overlay {
            Image(systemName: "book")
                .font(.system(size: 26, weight: .medium))
                .foregroundStyle(Color(red: 0.8, green: 0.88, blue: 1))
                .frame(width: 62, height: 62)
                .background(Color(red: 0.12, green: 0.26, blue: 0.48), in: .rect(cornerRadius: 18))
        }
    }
}

private struct CourseProgress: View {
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Ready to start")
                Spacer()
                Text(0.0, format: .percent).foregroundStyle(.blue)
            }
            .font(.subheadline.weight(.semibold))
            ProgressView(value: 0.0).tint(.blue)
        }
        .courseCard()
    }
}

private struct LessonRow: View {
    let number: Int
    let lesson: ContinueWatching
    let started: Bool
    let upNext: Bool

    private var tint: Color { lesson.isCompleted ? .teal : .blue }

    var body: some View {
        HStack(spacing: 12) {
            Text(number, format: .number.precision(.integerLength(2...)))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(started ? tint : Color.secondary)
                .frame(width: 36, height: 36)
                .background(started ? tint.opacity(0.12) : Color(.systemGroupedBackground),
                            in: .rect(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 5) {
                Text(lesson.lessonTitle).font(.subheadline.weight(.semibold))
                HStack {
                    Text(Duration.seconds(lesson.durationSeconds),
                         format: .units(allowed: [.minutes], width: .abbreviated))
                    if !lesson.isCompleted && lesson.progress > 0 {
                        Text(lesson.progress, format: .percent.precision(.fractionLength(0)))
                            .foregroundStyle(.blue)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            if lesson.isCompleted {
                Text("Complete").font(.caption.weight(.medium)).foregroundStyle(.teal)
            } else if started && upNext {
                Text("Up next").font(.caption.weight(.medium)).foregroundStyle(.blue)
            } else if !started {
                Image(systemName: "chevron.forward").font(.caption.bold()).foregroundStyle(.secondary)
                    .padding(.trailing, 8).accessibilityHidden(true)
            }
        }
        .padding(12)
        .background {
            if !started { Color(.secondarySystemGroupedBackground).clipShape(.rect(cornerRadius: 13)) }
        }
        .overlay {
            if !started { RoundedRectangle(cornerRadius: 13).strokeBorder(Color(.separator).opacity(0.45)) }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

private extension View {
    func courseCard() -> some View {
        padding(12)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 13))
            .overlay {
                RoundedRectangle(cornerRadius: 13)
                    .strokeBorder(Color(.separator).opacity(0.45), lineWidth: 1)
            }
    }
}

@MainActor
@Observable
public final class CatalogProgress {
    private(set) var counts: [UUID: Int] = [:]
    private(set) var activeID: UUID?

    public init() {}

    func record(_ id: UUID, lessons: [ContinueWatching]) {
        counts[id] = lessons.filter(\.isCompleted).count
        if lessons.contains(where: { $0.progress > 0 }) && lessons.contains(where: { !$0.isCompleted }) {
            activeID = id
        } else if activeID == id {
            activeID = nil
        }
    }
}

struct CourseBanner: View {
    let eyebrow: String
    let title: String
    let subtitle: String
    let count: Int
    let completed: Int?
    let showArrow: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 7) {
                    Text(eyebrow).textCase(.uppercase).font(.caption).foregroundStyle(.white.opacity(0.8))
                    Text(title).font(.title.bold()).fixedSize(horizontal: false, vertical: true)
                    Text("^[\(count) lesson](inflect: true) · \(subtitle)")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "book").font(.title).foregroundStyle(.white.opacity(0.8))
                        .frame(width: 70, height: 70)
                        .background(.blue.opacity(0.15), in: .rect(cornerRadius: 20))
                    if showArrow {
                        Image(systemName: "arrow.forward").frame(width: 36, height: 36)
                            .background(.blue.opacity(0.12), in: Circle())
                    }
                }
                .accessibilityHidden(true)
            }
            if let completed, count > 0 {
                let fraction = Double(completed) / Double(count)
                VStack(spacing: 8) {
                    HStack {
                        Text("\(completed) of \(count) lessons complete")
                        Spacer()
                        Text(fraction, format: .percent.precision(.fractionLength(0)))
                    }
                    .font(.subheadline.weight(.semibold))
                    ProgressView(value: fraction).tint(Color(red: 0.66, green: 0.8, blue: 1))
                }
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .background(
            LinearGradient(colors: [Color(red: 0.06, green: 0.15, blue: 0.28),
                                    Color(red: 0.13, green: 0.28, blue: 0.51)],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: .rect(cornerRadius: 22)
        )
    }
}
