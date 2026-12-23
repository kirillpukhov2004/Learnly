//
//  CatalogView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import SwiftUI

struct CatalogView: View {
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
        .navigationTitle("Catalog")
        .task { await presenter.loadIfNeeded() }
        .alert("Error", isPresented: isErrorAlertPresented) {
            Button("OK", role: .cancel) {
                presenter.dismissAlert()
            }
        } message: {
            Text(presenter.alertMessage ?? "")
        }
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
