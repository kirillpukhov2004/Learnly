//  AuthView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import SwiftUI
import AuthInterface

struct AuthView: View {
    @State private var presenter: AuthPresenter
    @State private var isPasswordVisible = false
    @State private var ignoreNextBlur = false
    @FocusState private var focusedField: AuthField?

    private let makeForgotPasswordView: (String) -> AnyView
    private let makeResetPasswordView: (String) -> AnyView

    init(
        presenter: AuthPresenter,
        makeForgotPasswordView: @escaping (String) -> AnyView,
        makeResetPasswordView: @escaping (String) -> AnyView
    ) {
        self._presenter = State(initialValue: presenter)
        self.makeForgotPasswordView = makeForgotPasswordView
        self.makeResetPasswordView = makeResetPasswordView
    }

    public var body: some View {
        Form {
            noticeBannerSection
            modePickerSection
            credentialsSection
            errorBannerSection
            submitButtonSection
            oauthSection
        }
        .navigationTitle(presenter.selectedAuthMode.navigationTitle)
        .navigationDestination(for: AuthRoute.self) { route in
            destination(for: route)
        }
        .navigationDestination(for: AuthDeepLinkRoute.self) { route in
            destination(for: route)
        }
        .scrollDismissesKeyboard(.interactively)
        .animation(.snappy, value: presenter.selectedAuthMode)
        .animation(.default, value: presenter.nameError)
        .animation(.default, value: presenter.emailError)
        .animation(.default, value: presenter.passwordError)
        .animation(.default, value: presenter.submissionError)
        .animation(.default, value: presenter.noticeMessage)
        .task {
            await presenter.loadNotice()
        }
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

private extension AuthView {
    var modePickerSection: some View {
        Section {
            Picker("Authentication Mode", selection: $presenter.selectedAuthMode) {
                ForEach(AuthMode.allCases, id: \.self) { option in
                    Text(option.segmentTitle).tag(option)
                }
            }
            .pickerStyle(.segmented)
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
            VStack {
                if presenter.selectedAuthMode == .login {
                    HStack {
                        Spacer()

                        Button {
                            presenter.forgotPassword()
                        } label: {
                            Text("Forgot password?")
                                .dynamicTypeSize(.small)
                        }
                        .buttonStyle(.borderless)
                    }
                }

                if presenter.selectedAuthMode == .signup {
                    let minLen = AuthPresenter.minimumPasswordLength
                    let maxLen = AuthPresenter.maximumPasswordLength
                    Text("Password must be \(minLen)–\(maxLen) characters (\(presenter.password.count)/\(maxLen)).")
                }
            }
        }
        .disabled(presenter.isAnyAuthInProgress)
    }

    @ViewBuilder
    var noticeBannerSection: some View {
        if let noticeMessage = presenter.noticeMessage {
            Section {
                HStack(spacing: 12) {
                    Label(noticeMessage, systemImage: "checkmark.circle.fill")
                        .font(.callout)
                        .foregroundStyle(.green)

                    Spacer()

                    Button {
                        presenter.dismissNotice()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.borderless)
                    .accessibilityLabel("Dismiss")
                }
                .listRowBackground(Color.green.opacity(0.1))
            }
        }
    }

    @ViewBuilder
    var errorBannerSection: some View {
        if let submissionError = presenter.submissionError {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Label(submissionError, systemImage: "exclamationmark.triangle.fill")
                        .font(.callout)
                        .foregroundStyle(.red)

                    if presenter.shouldOfferSwitchToLogin {
                        Button("Log In with This Email") {
                            presenter.switchToLoginWithCurrentEmail()
                        }
                        .font(.callout.weight(.semibold))
                    }
                }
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
            .disabled(presenter.isSubmitDisabled)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        }
    }

    @ViewBuilder
    var oauthSection: some View {
        Section {
            Button {
                presenter.logInWithGitHub()
            } label: {
                HStack(spacing: 8) {
                    if presenter.isOAuthLoading {
                        ProgressView()
                    }
                    Text("Continue with GitHub")
                        .fontWeight(.bold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        }
        .disabled(presenter.isOAuthDisabled)
    }
}

// MARK: - Field Rows

private extension AuthView {
    var nameFieldRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                Image(systemName: "person")
                    .foregroundStyle(presenter.nameError == nil ? Color.secondary : Color.red)
                    .frame(width: 20)
                    .accessibilityHidden(true)

                TextField("Name (optional)", text: $presenter.name)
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
        EmailField(email: $presenter.email, error: presenter.emailError)
            .submitLabel(.next)
            .focused($focusedField, equals: .email)
            .onSubmit {
                focusedField = .password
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
}

// MARK: - Helpers

private extension AuthView {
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

    @ViewBuilder
    func destination(for route: AuthRoute) -> some View {
        switch route {
        case .forgotPassword(let initialEmail):
            makeForgotPasswordView(initialEmail)
        case .resetPassword(let token):
            makeResetPasswordView(token)
        }
    }

    @ViewBuilder
    func destination(for route: AuthDeepLinkRoute) -> some View {
        switch route {
        case .resetPassword(let token):
            makeResetPasswordView(token)
        }
    }
}
