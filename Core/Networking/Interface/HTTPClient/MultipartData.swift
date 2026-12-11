//
//  MultipartData.swift
//  NetworkingInterface
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation

public struct MultipartData: Sendable, Equatable {
    public let name: String
    public let filename: String?
    public let mimeType: String?
    public let data: Data

    public init(
        name: String,
        filename: String? = nil,
        mimeType: String? = nil,
        data: Data
    ) {
        self.name = name
        self.filename = filename
        self.mimeType = mimeType
        self.data = data
    }
}
