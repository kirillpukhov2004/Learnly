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
        .coreInterface("Networking"),
        .external(name: "Apollo")
    ],
    testingDependencies: [
        .core("GraphQLAPI"),
        .external(name: "ApolloAPI")
    ],
    testsDependencies: [
        .coreInterface("Networking"),
        .external(name: "Apollo")
    ]
)
