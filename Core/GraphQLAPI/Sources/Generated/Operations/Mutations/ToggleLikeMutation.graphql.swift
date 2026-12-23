// @generated
// This file was automatically generated and should not be edited.

@_exported import ApolloAPI
@_spi(Execution) @_spi(Unsafe) import ApolloAPI

nonisolated public struct ToggleLikeMutation: GraphQLMutation {
  public static let operationName: String = "ToggleLike"
  public static let operationDocument: ApolloAPI.OperationDocument = .init(
    definition: .init(
      #"mutation ToggleLike($shortId: ID!) { toggleLike(shortId: $shortId) { __typename id likesCount likedByMe } }"#
    ))

  public var shortId: ID

  public init(shortId: ID) {
    self.shortId = shortId
  }

  @_spi(Unsafe) public var __variables: Variables? { ["shortId": shortId] }

  nonisolated public struct Data: GraphQLAPI.SelectionSet {
    @_spi(Unsafe) public let __data: DataDict
    @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

    @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Mutation }
    @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
      .field("toggleLike", ToggleLike.self, arguments: ["shortId": .variable("shortId")]),
    ] }
    @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
      ToggleLikeMutation.Data.self
    ] }

    /// Поставить или снять лайк, возвращает обновлённый шортс
    public var toggleLike: ToggleLike { __data["toggleLike"] }

    /// ToggleLike
    ///
    /// Parent Type: `Short`
    nonisolated public struct ToggleLike: GraphQLAPI.SelectionSet {
      @_spi(Unsafe) public let __data: DataDict
      @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

      @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Short }
      @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
        .field("__typename", String.self),
        .field("id", GraphQLAPI.ID.self),
        .field("likesCount", Int.self),
        .field("likedByMe", Bool.self),
      ] }
      @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
        ToggleLikeMutation.Data.ToggleLike.self
      ] }

      public var id: GraphQLAPI.ID { __data["id"] }
      public var likesCount: Int { __data["likesCount"] }
      public var likedByMe: Bool { __data["likedByMe"] }
    }
  }
}
