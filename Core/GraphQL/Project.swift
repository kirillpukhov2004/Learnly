import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.coreService(
    name: "GraphQL",
    interfaceDependencies: [
        .core("GraphQLAPI"),
        .external(name: "ApolloAPI")
    ],
    dependencies: [
        .core("GraphQLAPI"),
        .external(name: "Apollo")
    ],
    testingDependencies: [
        .core("GraphQLAPI"),
        .external(name: "ApolloAPI")
    ],
    testsDependencies: [
        .external(name: "Apollo")
    ]
)
