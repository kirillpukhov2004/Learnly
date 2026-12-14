//
//  AvatarImageProcessingError.swift
//  ProfileInterface
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import Foundation

public enum AvatarImageProcessingError: LocalizedError, Equatable, Sendable {
    case invalidImage
    case exceedsSizeLimit

    public var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Selected image could not be read."
        case .exceedsSizeLimit:
            return "Only JPEG and PNG images up to 2 MB are supported."
        }
    }
}
