//
//  CatalogView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import SwiftUI
import CatalogInterface

struct CatalogView: View {
    private let courseAssembly: CourseAssembly
    @State private var presenter: CatalogPresenter

    init(presenter: CatalogPresenter, courseAssembly: CourseAssembly) {
        self.courseAssembly = courseAssembly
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

            case .loaded:
                library
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationDestination(for: CatalogRoute.self) { route in
            switch route {
            case .courseDetails(let id):
                courseAssembly.build(courseID: id, catalog: presenter)
            }
        }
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

    @ViewBuilder
    private var library: some View {
        ScrollView {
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
                if let featured = presenter.featured {
                    courseButton(featured, featured: true)
                }
                let moreCourses = presenter.moreCourses
                if !moreCourses.isEmpty {
                    Text("More courses").font(.title2.bold())
                }
                ForEach(moreCourses) { course in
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

    @ViewBuilder
    private func courseButton(_ card: CatalogPresenter.Card, featured: Bool) -> some View {
        Button {
            presenter.didSelectCourse(with: card.id)
        } label: {
            if featured {
                CourseBanner(
                    eyebrow: card.isActive ? String(localized: "Continue learning")
                        : String(localized: "Featured course"),
                    title: card.course.title,
                    subtitle: card.course.category.rawValue,
                    count: card.course.lessonsCount,
                    completed: card.completed,
                    showArrow: true
                )
            } else {
                CatalogCard(course: card.course, fraction: card.fraction)
            }
        }
        .buttonStyle(.plain)
        .onAppear { Task { await presenter.loadMoreIfNeeded(after: card.course) } }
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
