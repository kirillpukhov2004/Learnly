// @generated
// This file was automatically generated and should not be edited.

import ApolloAPI

nonisolated public protocol SelectionSet: ApolloAPI.SelectionSet & ApolloAPI.RootSelectionSet & Swift.CustomDebugStringConvertible
where Schema == GraphQLAPI.SchemaMetadata {}

nonisolated public protocol InlineFragment: ApolloAPI.SelectionSet & ApolloAPI.InlineFragment & Swift.CustomDebugStringConvertible
where Schema == GraphQLAPI.SchemaMetadata {}

nonisolated public protocol MutableSelectionSet: ApolloAPI.MutableRootSelectionSet & Swift.CustomDebugStringConvertible
where Schema == GraphQLAPI.SchemaMetadata {}

nonisolated public protocol MutableInlineFragment: ApolloAPI.MutableSelectionSet & ApolloAPI.InlineFragment & Swift.CustomDebugStringConvertible
where Schema == GraphQLAPI.SchemaMetadata {}

nonisolated public enum SchemaMetadata: ApolloAPI.SchemaMetadata {
  public static let configuration: any ApolloAPI.SchemaConfiguration.Type = SchemaConfiguration.self

  private static let objectTypeMap: [String: ApolloAPI.Object] = [
    "ChatMessage": GraphQLAPI.Objects.ChatMessage,
    "ChatMessageConnection": GraphQLAPI.Objects.ChatMessageConnection,
    "ChatMessageEdge": GraphQLAPI.Objects.ChatMessageEdge,
    "ContinueWatching": GraphQLAPI.Objects.ContinueWatching,
    "Course": GraphQLAPI.Objects.Course,
    "CourseConnection": GraphQLAPI.Objects.CourseConnection,
    "CourseEdge": GraphQLAPI.Objects.CourseEdge,
    "Lesson": GraphQLAPI.Objects.Lesson,
    "LessonProgress": GraphQLAPI.Objects.LessonProgress,
    "Me": GraphQLAPI.Objects.Me,
    "Mutation": GraphQLAPI.Objects.Mutation,
    "PageInfo": GraphQLAPI.Objects.PageInfo,
    "Profile": GraphQLAPI.Objects.Profile,
    "Query": GraphQLAPI.Objects.Query,
    "Short": GraphQLAPI.Objects.Short,
    "ShortConnection": GraphQLAPI.Objects.ShortConnection,
    "ShortEdge": GraphQLAPI.Objects.ShortEdge
  ]

  @_spi(Execution) public static func objectType(forTypename typename: String) -> ApolloAPI.Object? {
    objectTypeMap[typename]
  }
}

nonisolated public enum Objects {}
nonisolated public enum Interfaces {}
nonisolated public enum Unions {}
