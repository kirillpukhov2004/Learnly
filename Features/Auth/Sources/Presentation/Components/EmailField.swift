//
//  EmailField.swift
//  Auth
//
//  Created by Kirill Pukhov on 16.12.2026.
//


import SwiftUI

struct EmailField: View {
    @Binding var email: String
    var error: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                Image(systemName: "envelope")
                    .foregroundStyle(error == nil ? Color.secondary : Color.red)
                    .frame(width: 20)
                    .accessibilityHidden(true)

                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }

            if let error {
                Label(error, systemImage: "exclamationmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }
}
