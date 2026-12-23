// @generated
// This file was automatically generated and should not be edited.

@_exported import ApolloAPI
@_spi(Execution) @_spi(Unsafe) import ApolloAPI

nonisolated public struct ProfileQuery: GraphQLQuery {
  public static let operationName: String = "Profile"
  public static let operationDocument: ApolloAPI.OperationDocument = .init(
    definition: .init(
      #"query Profile($id: ID!) { profile(id: $id) { __typename id displayName avatarUrl } }"#
    ))

  public var id: ID

  public init(id: ID) {
    self.id = id
  }

  @_spi(Unsafe) public var __variables: Variables? { ["id": id] }

  nonisolated public struct Data: GraphQLAPI.SelectionSet {
    @_spi(Unsafe) public let __data: DataDict
    @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

    @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Query }
    @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
      .field("profile", Profile?.self, arguments: ["id": .variable("id")]),
    ] }
    @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
      ProfileQuery.Data.self
    ] }

    /// Публичный профиль, null — такого пользователя нет
    public var profile: Profile? { __data["profile"] }

    /// Profile
    ///
    /// Parent Type: `Profile`
    nonisolated public struct Profile: GraphQLAPI.SelectionSet {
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
        ProfileQuery.Data.Profile.self
      ] }

      public var id: GraphQLAPI.ID { __data["id"] }
      public var displayName: String { __data["displayName"] }
      public var avatarUrl: String? { __data["avatarUrl"] }
    }
  }
}
