//
//  AuthView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import SwiftUI

struct AuthView: View {
    @State private var presenter: AuthPresenter
    @State private var isPasswordVisible = false
    @State private var ignoreNextBlur = false
    @FocusState private var focusedField: AuthField?

    init(presenter: AuthPresenter) {
        self._presenter = State(initialValue: presenter)
    }

    var body: some View {
        NavigationStack {
            Form {
                modePickerSection
                credentialsSection
                errorBannerSection
                submitButtonSection
            }
            .navigationTitle(presenter.selectedAuthMode.navigationTitle)
            .scrollDismissesKeyboard(.interactively)
            .animation(.snappy, value: presenter.selectedAuthMode)
            .animation(.default, value: presenter.nameError)
            .animation(.default, value: presenter.emailError)
            .animation(.default, value: presenter.passwordError)
            .animation(.default, value: presenter.submissionError)
            .onChange(of: presenter.selectedAuthMode) {
                if focusedField != nil {
                    ignoreNextBlur = true
                    focusedField = nil
                }
            }
            .onChange(of: focusedField) { previousField, _ in
                if ignoreNextBlur {
                    ignoreNextBlur = false
                    return
                }
                guard let previousField else { return }
                presenter.didEndEditing(previousField)
            }
            .onDisappear {
                presenter.cancelSubmission()
            }
        }
    }
}

private extension AuthView {
    var modePickerSection: some View {
        Section {
            Picker("Authentication Mode", selection: $presenter.selectedAuthMode) {
                ForEach(AuthMode.allCases, id: \.self) { option in
                    Text(option.segmentTitle).tag(option)
                }
            }
            .pickerStyle(.segmented)
            .disabled(presenter.isLoading)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        } header: {
            Text(presenter.selectedAuthMode.subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .textCase(nil)
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 12, trailing: 0))
        }
    }

    var credentialsSection: some View {
        Section {
            if presenter.selectedAuthMode == .signup {
                nameFieldRow
            }
            emailFieldRow
            passwordFieldRow
        } header: {
            Text("Account")
        } footer: {
            if presenter.selectedAuthMode == .signup {
                Text("Password must be at least \(AuthPresenter.minimumPasswordLength) characters.")
            }
        }
        .disabled(presenter.isLoading)
    }

    var nameFieldRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                Image(systemName: "person")
                    .foregroundStyle(presenter.nameError == nil ? Color.secondary : Color.red)
                    .frame(width: 20)
                    .accessibilityHidden(true)

                TextField("Name", text: $presenter.name)
                    .textContentType(.name)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.next)
                    .focused($focusedField, equals: .name)
                    .onSubmit {
                        focusedField = .email
                    }
            }

            if let error = presenter.nameError {
                fieldErrorLabel(error)
            }
        }
    }

    var emailFieldRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                Image(systemName: "envelope")
                    .foregroundStyle(presenter.emailError == nil ? Color.secondary : Color.red)
                    .frame(width: 20)
                    .accessibilityHidden(true)

                TextField("Email", text: $presenter.email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.next)
                    .focused($focusedField, equals: .email)
                    .onSubmit {
                        focusedField = .password
                    }
            }

            if let error = presenter.emailError {
                fieldErrorLabel(error)
            }
        }
    }

    var passwordFieldRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                Image(systemName: "lock")
                    .foregroundStyle(presenter.passwordError == nil ? Color.secondary : Color.red)
                    .frame(width: 20)
                    .accessibilityHidden(true)

                Group {
                    if isPasswordVisible {
                        TextField("Password", text: $presenter.password)
                    } else {
                        SecureField("Password", text: $presenter.password)
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textContentType(presenter.selectedAuthMode == .signup ? .newPassword : .password)
                .submitLabel(.go)
                .focused($focusedField, equals: .password)
                .onSubmit {
                    submitForm()
                }

                Button {
                    let wasFocused = focusedField == .password
                    isPasswordVisible.toggle()
                    if wasFocused {
                        focusedField = .password
                    }
                } label: {
                    Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                        .foregroundStyle(.secondary)
                        .contentTransition(.symbolEffect(.replace))
                }
                .buttonStyle(.borderless)
            }

            if let error = presenter.passwordError {
                fieldErrorLabel(error)
            }
        }
    }

    @ViewBuilder
    var errorBannerSection: some View {
        if let submissionError = presenter.submissionError {
            Section {
                Label(submissionError, systemImage: "exclamationmark.triangle.fill")
                    .font(.callout)
                    .foregroundStyle(.red)
                    .listRowBackground(Color.red.opacity(0.1))
            }
        }
    }

    var submitButtonSection: some View {
        Section {
            Button {
                submitForm()
            } label: {
                HStack(spacing: 8) {
                    if presenter.isLoading {
                        ProgressView()
                    }
                    Text(
                        presenter.isLoading
                        ? presenter.selectedAuthMode.loadingButtonTitle
                        : presenter.selectedAuthMode.submitButtonTitle
                    )
                    .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(presenter.isLoading)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        }
    }

    func fieldErrorLabel(_ message: String) -> some View {
        Label(message, systemImage: "exclamationmark.circle.fill")
            .font(.caption)
            .foregroundStyle(.red)
    }

    func submitForm() {
        if let invalidField = presenter.submit() {
            focusedField = invalidField
        } else {
            focusedField = nil
        }
    }
}
