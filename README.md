# Learnly
This project was created during the iOS Internship at Innowise company.
Learnly is an iOS application which allows users to browse different learning courses.

## Build & Run
In order to run application or tests you should follow these steps:

### Requirements
- Xcode (iOS 17.0+ / Swift 6)
- Tuist (`brew install tuist`)
- SwiftLint (`brew install swiftlint`)

Generate Xcode project:
```bash
tuist install
tuist generate
```

### Run application
1. Specify "Development Team" inside "Learnly" target settings
2. Select "Learnly" scheme
3. Choose the device you desire to run application on
4. Press `Cmd + R`

### Run tests
1. Specify "Development Team" inside "LearnlyTests" target settings
2. Choose the device you desire to run tests on
3. Press `Cmd + U`

## GraphQL Codegen
After editing `.graphql` operations in `Core/GraphQLAPI/Operations/` (or the schema in `Core/GraphQLAPI/Schema/schema.graphqls`), regenerate Swift types in `Core/GraphQLAPI/Sources/Generated/` using `apollo-ios-cli`.

1. Extract the CLI binary once (after `tuist install`):
```bash
tar -xzf Tuist/.build/checkouts/apollo-ios/CLI/apollo-ios-cli.tar.gz
```

2. Regenerate GraphQL types:
```bash
./apollo-ios-cli generate
```

If files were added or removed in `Core/GraphQLAPI/Sources/Generated/`, run `tuist generate` to refresh the Xcode workspace.

To update `schema.graphqls` from the backend before generating:
```bash
./apollo-ios-cli fetch-schema
```
