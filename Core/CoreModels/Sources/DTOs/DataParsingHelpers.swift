//
//  DataParsingHelpers.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import Foundation

// MARK: - ISO8601DateParser

public enum ISO8601DateParser {
    public static func parse(_ string: String) -> Date? {
        let withFractional = ISO8601DateFormatter()
        withFractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = withFractional.date(from: string) {
            return date
        }

        let standard = ISO8601DateFormatter()
        standard.formatOptions = [.withInternetDateTime]
        return standard.date(from: string)
    }
}

// MARK: - APIURLResolver

public enum APIURLResolver {
    public static func resolve(_ value: String?, baseURL: URL) -> URL? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty else {
            return nil
        }
        return URL(string: trimmed, relativeTo: baseURL)?.absoluteURL
    }
}
