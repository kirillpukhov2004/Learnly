//
//  ForgotPasswordView.swift
//  Auth
//
//  Created by Kirill Pukhov on 15.12.2026.
//

import SwiftUI

struct ForgotPasswordView: View {
    @State var presenter: ForgotPasswordPresenter

    var body: some View {
        Form {
            credentialsSection
            if presenter.isCodeSent {
                codeSection
            }
            errorBannerSection
            if presenter.isCodeSent {
                continueButtonSection
            }
            submitButtonSection
        }
        .navigationTitle("Forgot password")
        .scrollDismissesKeyboard(.interactively)
        .animation(.default, value: presenter.isCodeSent)
        .animation(.default, value: presenter.submissionError)
        .onDisappear {
            presenter.cancelSubmission()
        }
    }
}

extension ForgotPasswordView {
    var credentialsSection: some View {
        Section {
            EmailField(email: $presenter.email, error: presenter.emailError)
        } header: {
            Text("Enter the email of your account to receive the message with recovery instructions.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .textCase(nil)
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 12, trailing: 0))
        }
    }

    var codeSection: some View {
        Section {
            HStack(spacing: 12) {
                Image(systemName: "key")
                    .foregroundStyle(Color.secondary)
                    .frame(width: 20)
                    .accessibilityHidden(true)

                TextField("Reset code", text: $presenter.code)
                    .textContentType(.oneTimeCode)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.continue)
                    .onSubmit {
                        presenter.submitCode()
                    }
            }
        } header: {
            Text("Enter the reset code from your email.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .textCase(nil)
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 12, trailing: 0))
        }
        .disabled(presenter.isLoading)
    }

    var continueButtonSection: some View {
        Section {
            Button {
                presenter.submitCode()
            } label: {
                Text("Continue")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
            }
            .buttonStyle(.borderedProminent)
            .disabled(presenter.isContinueDisabled)
            .controlSize(.large)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        }
    }

    var submitButtonSection: some View {
        Section {
            if presenter.isCodeSent {
                sendCodeButton
                    .buttonStyle(.bordered)
            } else {
                sendCodeButton
                    .buttonStyle(.borderedProminent)
            }
        }
    }

    var sendCodeButton: some View {
        Button {
            presenter.submit()
        } label: {
            HStack(spacing: 8) {
                if presenter.isLoading {
                    ProgressView()
                }
                Text(presenter.isCodeSent ? "Resend Code" : "Send Reset Code")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
        }
        .disabled(presenter.isSubmitDisabled)
        .controlSize(.large)
        .listRowInsets(EdgeInsets())
        .listRowBackground(Color.clear)
    }

    @ViewBuilder
    var errorBannerSection: some View {
        if let submissionError = presenter.submissionError {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Label(submissionError, systemImage: "exclamationmark.triangle.fill")
                        .font(.callout)
                        .foregroundStyle(.red)
                }
                .listRowBackground(Color.red.opacity(0.1))
            }
        }
    }
}
