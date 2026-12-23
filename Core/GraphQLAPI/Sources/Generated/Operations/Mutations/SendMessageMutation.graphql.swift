// @generated
// This file was automatically generated and should not be edited.

@_exported import ApolloAPI
@_spi(Execution) @_spi(Unsafe) import ApolloAPI

nonisolated public struct SendMessageMutation: GraphQLMutation {
  public static let operationName: String = "SendMessage"
  public static let operationDocument: ApolloAPI.OperationDocument = .init(
    definition: .init(
      #"mutation SendMessage($lessonId: ID!, $text: String!) { sendMessage(lessonId: $lessonId, text: $text) { __typename id lessonId text createdAt author { __typename id displayName avatarUrl } } }"#
    ))

  public var lessonId: ID
  public var text: String

  public init(
    lessonId: ID,
    text: String
  ) {
    self.lessonId = lessonId
    self.text = text
  }

  @_spi(Unsafe) public var __variables: Variables? { [
    "lessonId": lessonId,
    "text": text
  ] }

  nonisolated public struct Data: GraphQLAPI.SelectionSet {
    @_spi(Unsafe) public let __data: DataDict
    @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

    @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Mutation }
    @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
      .field("sendMessage", SendMessage.self, arguments: [
        "lessonId": .variable("lessonId"),
        "text": .variable("text")
      ]),
    ] }
    @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
      SendMessageMutation.Data.self
    ] }

    /// Отправить сообщение в чат, подписчики WebSocket получат его сразу
    public var sendMessage: SendMessage { __data["sendMessage"] }

    /// SendMessage
    ///
    /// Parent Type: `ChatMessage`
    nonisolated public struct SendMessage: GraphQLAPI.SelectionSet {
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
        SendMessageMutation.Data.SendMessage.self
      ] }

      public var id: GraphQLAPI.ID { __data["id"] }
      public var lessonId: GraphQLAPI.ID { __data["lessonId"] }
      public var text: String { __data["text"] }
      public var createdAt: GraphQLAPI.DateTime? { __data["createdAt"] }
      public var author: Author { __data["author"] }

      /// SendMessage.Author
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
          SendMessageMutation.Data.SendMessage.Author.self
        ] }

        public var id: GraphQLAPI.ID { __data["id"] }
        public var displayName: String { __data["displayName"] }
        public var avatarUrl: String? { __data["avatarUrl"] }
      }
    }
  }
}
