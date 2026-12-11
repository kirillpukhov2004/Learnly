//
//  KeychainError.swift
//  Authorization
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation

public enum KeychainError: Error, Equatable {
    case unexpectedData
    case unhandledStatus(OSStatus)
}
