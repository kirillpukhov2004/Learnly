//
//  ResetPasswordView.swift
//  Auth
//
//  Created by Kirill Pukhov on 16.12.2026.
//

import SwiftUI

struct ResetPasswordView: View {
    @State private var presenter: ResetPasswordPresenter
    @State private var isPasswordVisible = false

    init(presenter: ResetPasswordPresenter) {
        self._presenter = State(initialValue: presenter)
    }

    var body: some View {
        Form {
            passwordSection
            errorBannerSection
            submitButtonSection
        }
        .navigationTitle("Reset Password")
        .scrollDismissesKeyboard(.interactively)
        .animation(.default, value: presenter.submissionError)
        .onDisappear {
            presenter.cancelSubmission()
        }
    }
}

private extension ResetPasswordView {
    var passwordSection: some View {
        Section {
            newPasswordRow
            confirmPasswordRow
        } header: {
            Text("Choose a new password for your account.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .textCase(nil)
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 12, trailing: 0))
        } footer: {
            let minLen = ResetPasswordPresenter.minimumPasswordLength
            let maxLen = ResetPasswordPresenter.maximumPasswordLength
            Text("Password must be \(minLen)–\(maxLen) characters (\(presenter.newPassword.count)/\(maxLen)).")
        }
        .disabled(presenter.isLoading)
    }

    var newPasswordRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                Image(systemName: "lock")
                    .foregroundStyle(presenter.newPasswordError == nil ? Color.secondary : Color.red)
                    .frame(width: 20)
                    .accessibilityHidden(true)

                Group {
                    if isPasswordVisible {
                        TextField("New password", text: $presenter.newPassword)
                    } else {
                        SecureField("New password", text: $presenter.newPassword)
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textContentType(.newPassword)
                .submitLabel(.next)

                Button {
                    isPasswordVisible.toggle()
                } label: {
                    Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                        .foregroundStyle(.secondary)
                        .contentTransition(.symbolEffect(.replace))
                }
                .buttonStyle(.borderless)
            }

            if let error = presenter.newPasswordError {
                fieldErrorLabel(error)
            }
        }
    }

    var confirmPasswordRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                Image(systemName: "lock")
                    .foregroundStyle(presenter.confirmPasswordError == nil ? Color.secondary : Color.red)
                    .frame(width: 20)
                    .accessibilityHidden(true)

                Group {
                    if isPasswordVisible {
                        TextField("Confirm password", text: $presenter.confirmPassword)
                    } else {
                        SecureField("Confirm password", text: $presenter.confirmPassword)
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textContentType(.newPassword)
                .submitLabel(.done)
                .onSubmit {
                    if !presenter.isSubmitDisabled {
                        presenter.submit()
                    }
                }
            }

            if let error = presenter.confirmPasswordError {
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
                presenter.submit()
            } label: {
                HStack(spacing: 8) {
                    if presenter.isLoading {
                        ProgressView()
                    }
                    Text(presenter.isLoading ? "Resetting Password..." : "Reset Password")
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

    func fieldErrorLabel(_ message: String) -> some View {
        Label(message, systemImage: "exclamationmark.circle.fill")
            .font(.caption)
            .foregroundStyle(.red)
    }
}
