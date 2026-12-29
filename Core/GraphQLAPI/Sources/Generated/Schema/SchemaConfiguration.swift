// @generated
// This file was automatically generated and can be edited to
// provide custom configuration for a generated GraphQL schema.
//
// Any changes to this file will not be overwritten by future
// code generation execution.

import ApolloAPI

nonisolated public enum SchemaConfiguration: ApolloAPI.SchemaConfiguration {
  public static func cacheKeyInfo(for type: ApolloAPI.Object, object: ApolloAPI.ObjectData) -> CacheKeyInfo? {
    switch type {
    case Objects.Course,
         Objects.Lesson,
         Objects.Profile,
         Objects.Me,
         Objects.ChatMessage,
         Objects.Short:
      guard let id = object["id"] as? String else {
        return nil
      }
      return CacheKeyInfo(id: id)
    default:
      return nil
    }
  }
}
