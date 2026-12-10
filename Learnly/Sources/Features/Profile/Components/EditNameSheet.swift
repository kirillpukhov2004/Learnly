//
//  EditNameSheet.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import SwiftUI

struct EditNameSheet: View {
    @Bindable var presenter: ProfilePresenter
    @FocusState private var isFieldFocused: Bool

    // MARK: - Body

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Display Name", text: $presenter.editedName)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .submitLabel(.done)
                        .focused($isFieldFocused)
                        .disabled(presenter.isSavingName)
                        .onSubmit {
                            Task { await presenter.saveName() }
                        }

                    if let error = presenter.editNameError {
                        Label(error, systemImage: "exclamationmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                } header: {
                    Text("Display Name")
                } footer: {
                    let count = presenter.trimmedEditedName.count
                    HStack {
                        Text("1–\(ProfilePresenter.maximumNameLength) characters")
                        Spacer()
                        Text("\(count) / \(ProfilePresenter.maximumNameLength)")
                            .foregroundStyle(count > ProfilePresenter.maximumNameLength ? .red : .secondary)
                    }
                }
            }
            .navigationTitle("Edit Name")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .interactiveDismissDisabled(presenter.isSavingName)
            .onAppear {
                isFieldFocused = true
            }
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") {
                presenter.isEditNameSheetPresented = false
            }
            .disabled(presenter.isSavingName)
        }

        ToolbarItem(placement: .confirmationAction) {
            Button {
                Task { await presenter.saveName() }
            } label: {
                if presenter.isSavingName {
                    ProgressView()
                } else {
                    Text("Save")
                        .fontWeight(.semibold)
                }
            }
            .disabled(!presenter.canSaveName)
        }
    }
}
