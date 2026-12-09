//
//  PageDTO.swift
//  Learnly
//
//  Created by Kirill Pukhov on 09.12.2026.
//

public struct PageDTO<Item: Decodable & Sendable>: Decodable, Sendable {
    public let items: [Item]
    public let nextCursor: String?

    public init(items: [Item], nextCursor: String?) {
        self.items = items
        self.nextCursor = nextCursor
    }
}
