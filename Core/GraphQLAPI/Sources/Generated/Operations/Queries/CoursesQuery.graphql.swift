// @generated
// This file was automatically generated and should not be edited.

@_exported import ApolloAPI
@_spi(Execution) @_spi(Unsafe) import ApolloAPI

nonisolated public struct CoursesQuery: GraphQLQuery {
  public static let operationName: String = "Courses"
  public static let operationDocument: ApolloAPI.OperationDocument = .init(
    definition: .init(
      #"query Courses($first: Int = 20, $category: CourseCategory, $search: String, $after: String) { courses(first: $first, category: $category, search: $search, after: $after) { __typename edges { __typename cursor node { __typename id title description category coverUrl createdAt lessonsCount totalDurationSec } } pageInfo { __typename hasNextPage endCursor } } }"#
    ))

  public var first: GraphQLNullable<Int32>
  public var category: GraphQLNullable<GraphQLEnum<CourseCategory>>
  public var search: GraphQLNullable<String>
  public var after: GraphQLNullable<String>

  public init(
    first: GraphQLNullable<Int32> = 20,
    category: GraphQLNullable<GraphQLEnum<CourseCategory>>,
    search: GraphQLNullable<String>,
    after: GraphQLNullable<String>
  ) {
    self.first = first
    self.category = category
    self.search = search
    self.after = after
  }

  @_spi(Unsafe) public var __variables: Variables? { [
    "first": first,
    "category": category,
    "search": search,
    "after": after
  ] }

  nonisolated public struct Data: GraphQLAPI.SelectionSet {
    @_spi(Unsafe) public let __data: DataDict
    @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

    @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.Query }
    @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
      .field("courses", Courses.self, arguments: [
        "first": .variable("first"),
        "category": .variable("category"),
        "search": .variable("search"),
        "after": .variable("after")
      ]),
    ] }
    @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
      CoursesQuery.Data.self
    ] }

    /// Каталог курсов
    public var courses: Courses { __data["courses"] }

    /// Courses
    ///
    /// Parent Type: `CourseConnection`
    nonisolated public struct Courses: GraphQLAPI.SelectionSet {
      @_spi(Unsafe) public let __data: DataDict
      @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

      @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.CourseConnection }
      @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
        .field("__typename", String.self),
        .field("edges", [Edge].self),
        .field("pageInfo", PageInfo.self),
      ] }
      @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
        CoursesQuery.Data.Courses.self
      ] }

      public var edges: [Edge] { __data["edges"] }
      public var pageInfo: PageInfo { __data["pageInfo"] }

      /// Courses.Edge
      ///
      /// Parent Type: `CourseEdge`
      nonisolated public struct Edge: GraphQLAPI.SelectionSet {
        @_spi(Unsafe) public let __data: DataDict
        @_spi(Unsafe) public init(_dataDict: DataDict) { __data = _dataDict }

        @_spi(Execution) public static var __parentType: any ApolloAPI.ParentType { GraphQLAPI.Objects.CourseEdge }
        @_spi(Execution) public static var __selections: [ApolloAPI.Selection] { [
          .field("__typename", String.self),
          .field("cursor", String.self),
          .field("node", Node.self),
        ] }
        @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
          CoursesQuery.Data.Courses.Edge.self
        ] }

        public var cursor: String { __data["cursor"] }
        public var node: Node { __data["node"] }

        /// Courses.Edge.Node
        ///
        /// Parent Type: `Course`
        nonisolated public struct Node: GraphQLAPI.SelectionSet {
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
          ] }
          @_spi(Execution) public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
            CoursesQuery.Data.Courses.Edge.Node.self
          ] }

          public var id: GraphQLAPI.ID { __data["id"] }
          public var title: String { __data["title"] }
          public var description: String { __data["description"] }
          public var category: GraphQLEnum<GraphQLAPI.CourseCategory> { __data["category"] }
          public var coverUrl: String? { __data["coverUrl"] }
          public var createdAt: GraphQLAPI.DateTime? { __data["createdAt"] }
          public var lessonsCount: Int { __data["lessonsCount"] }
          public var totalDurationSec: Int { __data["totalDurationSec"] }
        }
      }

      /// Courses.PageInfo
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
          CoursesQuery.Data.Courses.PageInfo.self
        ] }

        public var hasNextPage: Bool { __data["hasNextPage"] }
        /// Передай в after, чтобы получить следующую страницу
        public var endCursor: String? { __data["endCursor"] }
      }
    }
  }
}
