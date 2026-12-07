//
//  DTOMappingError.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

public enum DTOMappingError: Error {
    case invalidData(key: String, value: any Sendable)
}
