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
            errorBannerSection
            submitButtonSection
        }
        .navigationTitle("Forgot password")
        .scrollDismissesKeyboard(.interactively)
        .animation(.default, value: presenter.submissionError)
        .onDisappear {
            presenter.cancelSubmission()
        }
    }
}

extension ForgotPasswordView {
    var credentialsSection: some View {
        Section {
            emailFieldRow
        } header: {
            Text("Enter the email of your account to receive the message with recovery instructions.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .textCase(nil)
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 12, trailing: 0))
        }
    }

    var emailFieldRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                Image(systemName: "envelope")
                    .foregroundStyle(Color.secondary)
                    .frame(width: 20)
                    .accessibilityHidden(true)

                TextField("Email", text: $presenter.email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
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
                    Text("Submit")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
            }
            .buttonStyle(.borderedProminent)
            .disabled(presenter.isSubmitDisabled)
            .controlSize(.large)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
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
                }
                .listRowBackground(Color.red.opacity(0.1))
            }
        }
    }

    func fieldErrorLabel(_ message: String) -> some View {
        Label(message, systemImage: "exclamationmark.circle.fill")
            .font(.caption)
            .foregroundStyle(.red)
    }
}
