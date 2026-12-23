import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.coreLibrary(
    name: "GraphQLAPI",
    hasTests: false,
    dependencies: [
        .external(name: "ApolloAPI")
    ]
)
