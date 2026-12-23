// @generated
// This file was automatically generated and should not be edited.

@_exported import ApolloAPI
@_spi(Execution) @_spi(Unsafe) import ApolloAPI

nonisolated public struct UpdateProfileMutation: GraphQLMutation {
  public static let operationName: String = "UpdateProfile"
  public static let operationDocument: ApolloAPI.OperationDocument = .init(
    definition: .init(
      #"mutation UpdateProfile($displayName: String!) { updateProfile(displayName: $displayName) { __typename id email displayName avatarUrl hasPassword githubLinked createdAt } }"#
    ))

  public var displayName: String

  public init(displayName: String) {
    self.displayName = displayName
  }

  @_spi(Unsafe) public var __variables: Variables? { ["displayName": displayName] }

  nonisolated public struct Data: GraphQLAPI.SelectionSet {
    @_spi(Unsafe) public let __data: DataDict
    @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

    @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Mutation }
    @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
      .field("updateProfile", UpdateProfile.self, arguments: ["displayName": .variable("displayName")]),
    ] }
    @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
      UpdateProfileMutation.Data.self
    ] }

    /// Изменить имя
    public var updateProfile: UpdateProfile { __data["updateProfile"] }

    /// UpdateProfile
    ///
    /// Parent Type: `Me`
    nonisolated public struct UpdateProfile: GraphQLAPI.SelectionSet {
      @_spi(Unsafe) public let __data: DataDict
      @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

      @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Me }
      @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
        .field("__typename", String.self),
        .field("id", GraphQLAPI.ID.self),
        .field("email", String.self),
        .field("displayName", String.self),
        .field("avatarUrl", String?.self),
        .field("hasPassword", Bool.self),
        .field("githubLinked", Bool.self),
        .field("createdAt", GraphQLAPI.DateTime?.self),
      ] }
      @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
        UpdateProfileMutation.Data.UpdateProfile.self
      ] }

      public var id: GraphQLAPI.ID { __data["id"] }
      public var email: String { __data["email"] }
      public var displayName: String { __data["displayName"] }
      public var avatarUrl: String? { __data["avatarUrl"] }
      public var hasPassword: Bool { __data["hasPassword"] }
      public var githubLinked: Bool { __data["githubLinked"] }
      public var createdAt: GraphQLAPI.DateTime? { __data["createdAt"] }
    }
  }
}
