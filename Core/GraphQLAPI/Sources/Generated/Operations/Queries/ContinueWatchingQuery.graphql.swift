// @generated
// This file was automatically generated and should not be edited.

@_exported import ApolloAPI
@_spi(Execution) @_spi(Unsafe) import ApolloAPI

nonisolated public struct ContinueWatchingQuery: GraphQLQuery {
  public static let operationName: String = "ContinueWatching"
  public static let operationDocument: ApolloAPI.OperationDocument = .init(
    definition: .init(
      #"query ContinueWatching { continueWatching { __typename course { __typename id title coverUrl } lesson { __typename id courseId position title durationSec hlsUrl progress { __typename positionSec completed updatedAt } } } }"#
    ))

  public init() {}

  nonisolated public struct Data: GraphQLAPI.SelectionSet {
    @_spi(Unsafe) public let __data: DataDict
    @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

    @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Query }
    @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
      .field("continueWatching", [ContinueWatching].self),
    ] }
    @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
      ContinueWatchingQuery.Data.self
    ] }

    /// Начатые уроки, свежие сверху
    public var continueWatching: [ContinueWatching] { __data["continueWatching"] }

    /// ContinueWatching
    ///
    /// Parent Type: `ContinueWatching`
    nonisolated public struct ContinueWatching: GraphQLAPI.SelectionSet {
      @_spi(Unsafe) public let __data: DataDict
      @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

      @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.ContinueWatching }
      @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
        .field("__typename", String.self),
        .field("course", Course.self),
        .field("lesson", Lesson.self),
      ] }
      @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
        ContinueWatchingQuery.Data.ContinueWatching.self
      ] }

      public var course: Course { __data["course"] }
      public var lesson: Lesson { __data["lesson"] }

      /// ContinueWatching.Course
      ///
      /// Parent Type: `Course`
      nonisolated public struct Course: GraphQLAPI.SelectionSet {
        @_spi(Unsafe) public let __data: DataDict
        @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

        @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Course }
        @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
          .field("__typename", String.self),
          .field("id", GraphQLAPI.ID.self),
          .field("title", String.self),
          .field("coverUrl", String?.self),
        ] }
        @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
          ContinueWatchingQuery.Data.ContinueWatching.Course.self
        ] }

        public var id: GraphQLAPI.ID { __data["id"] }
        public var title: String { __data["title"] }
        public var coverUrl: String? { __data["coverUrl"] }
      }

      /// ContinueWatching.Lesson
      ///
      /// Parent Type: `Lesson`
      nonisolated public struct Lesson: GraphQLAPI.SelectionSet {
        @_spi(Unsafe) public let __data: DataDict
        @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

        @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Lesson }
        @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
          .field("__typename", String.self),
          .field("id", GraphQLAPI.ID.self),
          .field("courseId", GraphQLAPI.ID.self),
          .field("position", Int.self),
          .field("title", String.self),
          .field("durationSec", Int.self),
          .field("hlsUrl", String.self),
          .field("progress", Progress?.self),
        ] }
        @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
          ContinueWatchingQuery.Data.ContinueWatching.Lesson.self
        ] }

        public var id: GraphQLAPI.ID { __data["id"] }
        public var courseId: GraphQLAPI.ID { __data["courseId"] }
        public var position: Int { __data["position"] }
        public var title: String { __data["title"] }
        public var durationSec: Int { __data["durationSec"] }
        public var hlsUrl: String { __data["hlsUrl"] }
        /// Мой прогресс, null — урок ещё не открывали
        public var progress: Progress? { __data["progress"] }

        /// ContinueWatching.Lesson.Progress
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
            ContinueWatchingQuery.Data.ContinueWatching.Lesson.Progress.self
          ] }

          public var positionSec: Int { __data["positionSec"] }
          public var completed: Bool { __data["completed"] }
          public var updatedAt: GraphQLAPI.DateTime? { __data["updatedAt"] }
        }
      }
    }
  }
}
