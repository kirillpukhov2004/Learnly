// @generated
// This file was automatically generated and should not be edited.

@_exported import ApolloAPI
@_spi(Execution) @_spi(Unsafe) import ApolloAPI

nonisolated public struct CourseQuery: GraphQLQuery {
  public static let operationName: String = "Course"
  public static let operationDocument: ApolloAPI.OperationDocument = .init(
    definition: .init(
      #"query Course($id: ID!) { course(id: $id) { __typename id title description category coverUrl createdAt lessonsCount totalDurationSec lessons { __typename id courseId position title durationSec hlsUrl progress { __typename positionSec completed updatedAt } } } }"#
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
      .field("course", Course?.self, arguments: ["id": .variable("id")]),
    ] }
    @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
      CourseQuery.Data.self
    ] }

    /// Курс с уроками и моим прогрессом, null — такого курса нет
    public var course: Course? { __data["course"] }

    /// Course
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
        .field("description", String.self),
        .field("category", GraphQLEnum<GraphQLAPI.CourseCategory>.self),
        .field("coverUrl", String?.self),
        .field("createdAt", GraphQLAPI.DateTime?.self),
        .field("lessonsCount", Int.self),
        .field("totalDurationSec", Int.self),
        .field("lessons", [Lesson].self),
      ] }
      @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
        CourseQuery.Data.Course.self
      ] }

      public var id: GraphQLAPI.ID { __data["id"] }
      public var title: String { __data["title"] }
      public var description: String { __data["description"] }
      public var category: GraphQLEnum<GraphQLAPI.CourseCategory> { __data["category"] }
      public var coverUrl: String? { __data["coverUrl"] }
      public var createdAt: GraphQLAPI.DateTime? { __data["createdAt"] }
      public var lessonsCount: Int { __data["lessonsCount"] }
      public var totalDurationSec: Int { __data["totalDurationSec"] }
      /// Уроки по порядку
      public var lessons: [Lesson] { __data["lessons"] }

      /// Course.Lesson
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
          CourseQuery.Data.Course.Lesson.self
        ] }

        public var id: GraphQLAPI.ID { __data["id"] }
        public var courseId: GraphQLAPI.ID { __data["courseId"] }
        public var position: Int { __data["position"] }
        public var title: String { __data["title"] }
        public var durationSec: Int { __data["durationSec"] }
        public var hlsUrl: String { __data["hlsUrl"] }
        /// Мой прогресс, null — урок ещё не открывали
        public var progress: Progress? { __data["progress"] }

        /// Course.Lesson.Progress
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
            CourseQuery.Data.Course.Lesson.Progress.self
          ] }

          public var positionSec: Int { __data["positionSec"] }
          public var completed: Bool { __data["completed"] }
          public var updatedAt: GraphQLAPI.DateTime? { __data["updatedAt"] }
        }
      }
    }
  }
}
