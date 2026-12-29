// @generated
// This file was automatically generated and should not be edited.

@_exported import ApolloAPI
@_spi(Execution) @_spi(Unsafe) import ApolloAPI

nonisolated public struct ShortsQuery: GraphQLQuery {
  public static let operationName: String = "Shorts"
  public static let operationDocument: ApolloAPI.OperationDocument = .init(
    definition: .init(
      #"query Shorts($first: Int = 10, $after: String) { shorts(first: $first, after: $after) { __typename edges { __typename cursor node { __typename id videoUrl caption likesCount likedByMe createdAt author { __typename id displayName avatarUrl } } } pageInfo { __typename hasNextPage endCursor } } }"#
    ))

  public var first: GraphQLNullable<Int32>
  public var after: GraphQLNullable<String>

  public init(
    first: GraphQLNullable<Int32> = 10,
    after: GraphQLNullable<String>
  ) {
    self.first = first
    self.after = after
  }

  @_spi(Unsafe) public var __variables: Variables? { [
    "first": first,
    "after": after
  ] }

  nonisolated public struct Data: GraphQLAPI.SelectionSet {
    @_spi(Unsafe) public let __data: DataDict
    @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

    @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Query }
    @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
      .field("shorts", Shorts.self, arguments: [
        "first": .variable("first"),
        "after": .variable("after")
      ]),
    ] }
    @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
      ShortsQuery.Data.self
    ] }

    /// Лента шортсов, новые сверху
    public var shorts: Shorts { __data["shorts"] }

    /// Shorts
    ///
    /// Parent Type: `ShortConnection`
    nonisolated public struct Shorts: GraphQLAPI.SelectionSet {
      @_spi(Unsafe) public let __data: DataDict
      @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

      @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.ShortConnection }
      @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
        .field("__typename", String.self),
        .field("edges", [Edge].self),
        .field("pageInfo", PageInfo.self),
      ] }
      @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
        ShortsQuery.Data.Shorts.self
      ] }

      public var edges: [Edge] { __data["edges"] }
      public var pageInfo: PageInfo { __data["pageInfo"] }

      /// Shorts.Edge
      ///
      /// Parent Type: `ShortEdge`
      nonisolated public struct Edge: GraphQLAPI.SelectionSet {
        @_spi(Unsafe) public let __data: DataDict
        @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

        @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.ShortEdge }
        @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
          .field("__typename", String.self),
          .field("cursor", String.self),
          .field("node", Node.self),
        ] }
        @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
          ShortsQuery.Data.Shorts.Edge.self
        ] }

        public var cursor: String { __data["cursor"] }
        public var node: Node { __data["node"] }

        /// Shorts.Edge.Node
        ///
        /// Parent Type: `Short`
        nonisolated public struct Node: GraphQLAPI.SelectionSet {
          @_spi(Unsafe) public let __data: DataDict
          @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

          @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Short }
          @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
            .field("__typename", String.self),
            .field("id", GraphQLAPI.ID.self),
            .field("videoUrl", String.self),
            .field("caption", String?.self),
            .field("likesCount", Int.self),
            .field("likedByMe", Bool.self),
            .field("createdAt", GraphQLAPI.DateTime?.self),
            .field("author", Author.self),
          ] }
          @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
            ShortsQuery.Data.Shorts.Edge.Node.self
          ] }

          public var id: GraphQLAPI.ID { __data["id"] }
          public var videoUrl: String { __data["videoUrl"] }
          public var caption: String? { __data["caption"] }
          public var likesCount: Int { __data["likesCount"] }
          public var likedByMe: Bool { __data["likedByMe"] }
          public var createdAt: GraphQLAPI.DateTime? { __data["createdAt"] }
          public var author: Author { __data["author"] }

          /// Shorts.Edge.Node.Author
          ///
          /// Parent Type: `Profile`
          nonisolated public struct Author: GraphQLAPI.SelectionSet {
            @_spi(Unsafe) public let __data: DataDict
            @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

            @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Profile }
            @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
              .field("__typename", String.self),
              .field("id", GraphQLAPI.ID.self),
              .field("displayName", String.self),
              .field("avatarUrl", String?.self),
            ] }
            @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
              ShortsQuery.Data.Shorts.Edge.Node.Author.self
            ] }

            public var id: GraphQLAPI.ID { __data["id"] }
            public var displayName: String { __data["displayName"] }
            public var avatarUrl: String? { __data["avatarUrl"] }
          }
        }
      }

      /// Shorts.PageInfo
      ///
      /// Parent Type: `PageInfo`
      nonisolated public struct PageInfo: GraphQLAPI.SelectionSet {
        @_spi(Unsafe) public let __data: DataDict
        @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

        @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.PageInfo }
        @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
          .field("__typename", String.self),
          .field("hasNextPage", Bool.self),
          .field("endCursor", String?.self),
        ] }
        @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
          ShortsQuery.Data.Shorts.PageInfo.self
        ] }

        public var hasNextPage: Bool { __data["hasNextPage"] }
        /// Передай в after, чтобы получить следующую страницу
        public var endCursor: String? { __data["endCursor"] }
      }
    }
  }
}
