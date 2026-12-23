// @generated
// This file was automatically generated and should not be edited.

@_exported import ApolloAPI
@_spi(Execution) @_spi(Unsafe) import ApolloAPI

nonisolated public struct SaveProgressMutation: GraphQLMutation {
  public static let operationName: String = "SaveProgress"
  public static let operationDocument: ApolloAPI.OperationDocument = .init(
    definition: .init(
      #"mutation SaveProgress($lessonId: ID!, $positionSec: Int!, $completed: Boolean) { saveProgress( lessonId: $lessonId positionSec: $positionSec completed: $completed ) { __typename id progress { __typename positionSec completed updatedAt } } }"#
    ))

  public var lessonId: ID
  public var positionSec: Int32
  public var completed: GraphQLNullable<Bool>

  public init(
    lessonId: ID,
    positionSec: Int32,
    completed: GraphQLNullable<Bool>
  ) {
    self.lessonId = lessonId
    self.positionSec = positionSec
    self.completed = completed
  }

  @_spi(Unsafe) public var __variables: Variables? { [
    "lessonId": lessonId,
    "positionSec": positionSec,
    "completed": completed
  ] }

  nonisolated public struct Data: GraphQLAPI.SelectionSet {
    @_spi(Unsafe) public let __data: DataDict
    @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

    @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Mutation }
    @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
      .field("saveProgress", SaveProgress.self, arguments: [
        "lessonId": .variable("lessonId"),
        "positionSec": .variable("positionSec"),
        "completed": .variable("completed")
      ]),
    ] }
    @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
      SaveProgressMutation.Data.self
    ] }

    /// Сохранить прогресс, возвращает обновлённый урок
    public var saveProgress: SaveProgress { __data["saveProgress"] }

    /// SaveProgress
    ///
    /// Parent Type: `Lesson`
    nonisolated public struct SaveProgress: GraphQLAPI.SelectionSet {
      @_spi(Unsafe) public let __data: DataDict
      @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

      @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Lesson }
      @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
        .field("__typename", String.self),
        .field("id", GraphQLAPI.ID.self),
        .field("progress", Progress?.self),
      ] }
      @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
        SaveProgressMutation.Data.SaveProgress.self
      ] }

      public var id: GraphQLAPI.ID { __data["id"] }
      /// Мой прогресс, null — урок ещё не открывали
      public var progress: Progress? { __data["progress"] }

      /// SaveProgress.Progress
      ///
      /// Parent Type: `LessonProgress`
      nonisolated public struct Progress: GraphQLAPI.SelectionSet {
        @_spi(Unsafe) public let __data: DataDict
        @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

        @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.LessonProgress }
        @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
          .field("__typename", String.self),
          .field("positionSec", Int.self),
          .field("completed", Bool.self),
          .field("updatedAt", GraphQLAPI.DateTime?.self),
        ] }
        @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
          SaveProgressMutation.Data.SaveProgress.Progress.self
        ] }

        public var positionSec: Int { __data["positionSec"] }
        public var completed: Bool { __data["completed"] }
        public var updatedAt: GraphQLAPI.DateTime? { __data["updatedAt"] }
      }
    }
  }
}
