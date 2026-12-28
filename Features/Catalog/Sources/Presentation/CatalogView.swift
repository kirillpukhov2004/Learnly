//
//  CatalogView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import SwiftUI
import CatalogInterface

struct CatalogView: View {
    @State private var presenter: CatalogPresenter

    @State private var isSearching = false

    private var searchText: Binding<String> {
        Binding(
            get: { presenter.searchText },
            set: { presenter.didUpdateSearchText($0) }
        )
    }

    private var selectedCategory: Binding<CourseCategory?> {
        Binding(
            get: { presenter.selectedCategory },
            set: { presenter.didSelectCategory($0) }
        )
    }

    private var isErrorAlertPresented: Binding<Bool> {
        Binding(
            get: { presenter.alertMessage != nil },
            set: { isPresented in
                if !isPresented { presenter.dismissAlert() }
            }
        )
    }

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
                List {
                    ForEach(courses) { course in
                        Button {
                            presenter.didSelectCourse(with: course.id)
                        } label: {
                            Text(course.title)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .tint(.primary)
                        .onAppear {
                            Task { await presenter.loadMoreIfNeeded(after: course) }
                        }
                    }

                    if presenter.isLoadingMore {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                    }
                }
                .refreshable {
                    await presenter.refresh()
                }
            }
        }
        .task { await presenter.loadIfNeeded() }
        .navigationTitle("Catalog")
        .searchable(text: searchText, isPresented: $isSearching, placement: .automatic)
        .searchScopes(selectedCategory, activation: .onSearchPresentation) {
            Text("All").tag(CourseCategory?.none)

            ForEach(presenter.availableCategories) { category in
                Text(category.displayName).tag(category)
            }
        }
        .onChange(of: isSearching) { _, _ in
            presenter.clearFilters()
        }
        .onSubmit(of: .search) {
            presenter.submitSearch()
        }
        .onDisappear {
            presenter.cancelTasks()
        }
        .alert("Error", isPresented: isErrorAlertPresented) {
            Button("OK", role: .cancel) {
                presenter.dismissAlert()
            }
        } message: {
            Text(presenter.alertMessage ?? "")
        }
    }
}
