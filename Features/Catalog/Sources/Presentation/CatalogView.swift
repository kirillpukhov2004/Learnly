//
//  CatalogView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import SwiftUI
import CatalogInterface

struct CatalogView: View {
    @Environment(CatalogProgress.self) private var progress: CatalogProgress?
    @State private var presenter: CatalogPresenter

    init(presenter: CatalogPresenter) {
        self._presenter = State(initialValue: presenter)
    }

    var body: some View {
        Group {
            switch presenter.state {
            case .loading:
                ProgressView("Loading courses...")

            case .empty:
                ContentUnavailableView {
                    Label("No Courses", systemImage: "books.vertical")
                } description: {
                    Text("There are no courses available right now.")
                } actions: {
                    Button("Refresh") {
                        Task { await presenter.reload() }
                    }
                    .buttonStyle(.borderedProminent)
                }

            case .error(let message):
                ContentUnavailableView {
                    Label("Something Went Wrong", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(message)
                } actions: {
                    Button("Reload") {
                        Task { await presenter.reload() }
                    }
                    .buttonStyle(.borderedProminent)
                }

            case .loaded(let courses):
                library(courses)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Catalog")
        .toolbar(.hidden, for: .navigationBar)
        .task { await presenter.loadIfNeeded() }
        .alert("Error", isPresented: isErrorAlertPresented) {
            Button("OK", role: .cancel) {
                presenter.dismissAlert()
            }
        } message: {
            Text(presenter.alertMessage ?? "")
        }
    }

    private func library(_ courses: [CourseSummary]) -> some View {
        let featured = courses.first { $0.id == progress?.activeID } ?? courses.first
        return ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 10) {
                    Image(systemName: "book").font(.headline).foregroundStyle(.white)
                        .frame(width: 36, height: 36).background(.blue, in: .rect(cornerRadius: 10))
                    Text("Learnly").font(.title2.bold())
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text("Catalog").font(.largeTitle.bold())
                    Text("Explore the learning library.").foregroundStyle(.secondary)
                }
                if let featured {
                    courseButton(featured, featured: true)
                }
                if courses.count > 1 {
                    Text("More courses").font(.title2.bold())
                }
                ForEach(courses.filter { $0.id != featured?.id }) { course in
                    courseButton(course, featured: false)
                }
                if presenter.isLoadingMore {
                    ProgressView().frame(maxWidth: .infinity)
                }
            }
            .padding(24)
        }
        .refreshable { await presenter.refresh() }
    }

    private func courseButton(_ course: CourseSummary, featured: Bool) -> some View {
        let completed = progress?.counts[course.id]
        return Button {
            presenter.didSelectCourse(with: course.id)
        } label: {
            if featured {
                CourseBanner(
                    eyebrow: progress?.activeID == course.id ? String(localized: "Continue learning")
                        : String(localized: "Featured course"),
                    title: course.title,
                    subtitle: course.category.rawValue,
                    count: course.lessonsCount,
                    completed: completed,
                    showArrow: true
                )
            } else {
                CatalogCard(course: course, completed: completed)
            }
        }
        .buttonStyle(.plain)
        .onAppear { Task { await presenter.loadMoreIfNeeded(after: course) } }
    }

    private var isErrorAlertPresented: Binding<Bool> {
        Binding(
            get: { presenter.alertMessage != nil },
            set: { isPresented in
                if !isPresented { presenter.dismissAlert() }
            }
        )
    }
}

private struct CatalogCard: View {
    let course: CourseSummary
    let completed: Int?

    private var fraction: Double? {
        guard let completed, course.lessonsCount > 0 else { return nil }
        return Double(completed) / Double(course.lessonsCount)
    }

    var body: some View {
        VStack(spacing: 15) {
            HStack(spacing: 12) {
                Image(systemName: "book").font(.title3).foregroundStyle(.purple)
                    .frame(width: 42, height: 42).background(.purple.opacity(0.1), in: .rect(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 4) {
                    Text(course.title).font(.headline)
                    Text("^[\(course.lessonsCount) lesson](inflect: true) · \(course.category.rawValue)")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                if let fraction {
                    Text(fraction, format: .percent.precision(.fractionLength(0)))
                        .font(.subheadline.bold()).foregroundStyle(.blue)
                }
            }
            if let fraction {
                ProgressView(value: fraction).tint(.blue)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 18))
        .overlay { RoundedRectangle(cornerRadius: 18).strokeBorder(Color(.separator).opacity(0.45)) }
    }
}
