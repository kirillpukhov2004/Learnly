// @generated
// This file was automatically generated and should not be edited.

@_exported import ApolloAPI
@_spi(Execution) @_spi(Unsafe) import ApolloAPI

nonisolated public struct MessagesQuery: GraphQLQuery {
  public static let operationName: String = "Messages"
  public static let operationDocument: ApolloAPI.OperationDocument = .init(
    definition: .init(
      #"query Messages($lessonId: ID!, $first: Int = 30, $after: String) { messages(lessonId: $lessonId, first: $first, after: $after) { __typename edges { __typename cursor node { __typename id lessonId text createdAt author { __typename id displayName avatarUrl } } } pageInfo { __typename hasNextPage endCursor } } }"#
    ))

  public var lessonId: ID
  public var first: GraphQLNullable<Int32>
  public var after: GraphQLNullable<String>

  public init(
    lessonId: ID,
    first: GraphQLNullable<Int32> = 30,
    after: GraphQLNullable<String>
  ) {
    self.lessonId = lessonId
    self.first = first
    self.after = after
  }

  @_spi(Unsafe) public var __variables: Variables? { [
    "lessonId": lessonId,
    "first": first,
    "after": after
  ] }

  nonisolated public struct Data: GraphQLAPI.SelectionSet {
    @_spi(Unsafe) public let __data: DataDict
    @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

    @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Query }
    @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
      .field("messages", Messages.self, arguments: [
        "lessonId": .variable("lessonId"),
        "first": .variable("first"),
        "after": .variable("after")
      ]),
    ] }
    @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
      MessagesQuery.Data.self
    ] }

    /// История чата урока, новые сверху
    public var messages: Messages { __data["messages"] }

    /// Messages
    ///
    /// Parent Type: `ChatMessageConnection`
    nonisolated public struct Messages: GraphQLAPI.SelectionSet {
      @_spi(Unsafe) public let __data: DataDict
      @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

      @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.ChatMessageConnection }
      @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
        .field("__typename", String.self),
        .field("edges", [Edge].self),
        .field("pageInfo", PageInfo.self),
      ] }
      @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
        MessagesQuery.Data.Messages.self
      ] }

      public var edges: [Edge] { __data["edges"] }
      public var pageInfo: PageInfo { __data["pageInfo"] }

      /// Messages.Edge
      ///
      /// Parent Type: `ChatMessageEdge`
      nonisolated public struct Edge: GraphQLAPI.SelectionSet {
        @_spi(Unsafe) public let __data: DataDict
        @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

        @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.ChatMessageEdge }
        @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
          .field("__typename", String.self),
          .field("cursor", String.self),
          .field("node", Node.self),
        ] }
        @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
          MessagesQuery.Data.Messages.Edge.self
        ] }

        public var cursor: String { __data["cursor"] }
        public var node: Node { __data["node"] }

        /// Messages.Edge.Node
        ///
        /// Parent Type: `ChatMessage`
        nonisolated public struct Node: GraphQLAPI.SelectionSet {
          @_spi(Unsafe) public let __data: DataDict
          @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

          @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.ChatMessage }
          @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
            .field("__typename", String.self),
            .field("id", GraphQLAPI.ID.self),
            .field("lessonId", GraphQLAPI.ID.self),
            .field("text", String.self),
            .field("createdAt", GraphQLAPI.DateTime?.self),
            .field("author", Author.self),
          ] }
          @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
            MessagesQuery.Data.Messages.Edge.Node.self
          ] }

          public var id: GraphQLAPI.ID { __data["id"] }
          public var lessonId: GraphQLAPI.ID { __data["lessonId"] }
          public var text: String { __data["text"] }
          public var createdAt: GraphQLAPI.DateTime? { __data["createdAt"] }
          public var author: Author { __data["author"] }

          /// Messages.Edge.Node.Author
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
              MessagesQuery.Data.Messages.Edge.Node.Author.self
            ] }

            public var id: GraphQLAPI.ID { __data["id"] }
            public var displayName: String { __data["displayName"] }
            public var avatarUrl: String? { __data["avatarUrl"] }
          }
        }
      }

      /// Messages.PageInfo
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
          MessagesQuery.Data.Messages.PageInfo.self
        ] }

        public var hasNextPage: Bool { __data["hasNextPage"] }
        /// Передай в after, чтобы получить следующую страницу
        public var endCursor: String? { __data["endCursor"] }
      }
    }
  }
}
