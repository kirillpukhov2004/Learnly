//
//  EmailValidator.swift
//  Auth
//
//  Created by Kirill Pukhov on 16.12.2026.
//

import Foundation


struct EmailValidator: Sendable {
    private let emailRegexPattern = /[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/

    func isValid(_ value: String) -> Bool {
        guard value.wholeMatch(of: emailRegexPattern) != nil,
              let localPart = value.split(separator: "@").first else {
            return false
        }
        return !localPart.hasPrefix(".")
            && !localPart.hasSuffix(".")
            && !localPart.contains("..")
    }
}
