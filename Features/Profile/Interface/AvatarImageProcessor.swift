//
//  AvatarImageProcessor.swift
//  ProfileInterface
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import Foundation

public protocol AvatarImageProcessor: Sendable {
    func prepareJPEGData(from rawData: Data) throws -> Data
}
