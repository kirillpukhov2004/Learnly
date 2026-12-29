//
//  GraphQLCachePolicy.swift
//  GraphQLInterface
//

public enum GraphQLCachePolicy: Sendable, Hashable {
    case cacheFirst
    case networkFirst
    case networkOnly
    case cacheOnly
}
