//
//  ProfileRepositoryTests.swift
//  LearnlyTests
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import Foundation
import Testing
@testable import Learnly

@Suite
struct ProfileRepositoryTests {
    @Test("fetchProfile requests GET /api/v1/me and maps User")
    func fetchProfileMapsUser() async throws {
        let authenticatedClient = MockHTTPClient { request in
            let response = makeResponse(url: request.url, statusCode: 200)
            return (Self.mockUserJSON(), response)
        }
        let sut = makeSUT(authenticatedClient: authenticatedClient)

        let user = try await sut.fetchProfile()

        #expect(user.email == "alice@learnly.test")
        #expect(user.name == "Alice")
        #expect(user.avatarURL?.absoluteString == "https://example.test/files/avatars/avatar-1.jpg")
        #expect(user.isGitHubLinked == true)

        let request = try #require(await authenticatedClient.receivedRequests.first)
        #expect(request.url?.path() == "/api/v1/me")
        #expect(request.httpMethod == "GET")
    }

    @Test("fetchContinueWatching requests GET /api/v1/me/progress and computes progress")
    func fetchContinueWatchingMapsItemsAndEmptyArray() async throws {
        let populatedClient = MockHTTPClient { request in
            (Self.mockProgressJSON, makeResponse(url: request.url, statusCode: 200))
        }
        let sut = makeSUT(authenticatedClient: populatedClient)

        let items = try await sut.fetchContinueWatching()

        #expect(items.count == 2)
        #expect(items[0].lessonTitle == "@State and @Binding")
        #expect(items[0].courseTitle == "SwiftUI Basics")
        #expect(items[0].isCompleted == false)
        #expect(abs(items[0].progress - (125.0 / 420.0)) < 0.0001)
        #expect(items[1].isCompleted == true)
        #expect(items[1].progress == 1.0)

        let request = try #require(await populatedClient.receivedRequests.first)
        #expect(request.url?.path() == "/api/v1/me/progress")
        #expect(request.httpMethod == "GET")

        let emptyClient = MockHTTPClient { request in
            (Data("[]".utf8), makeResponse(url: request.url, statusCode: 200))
        }
        let emptyItems = try await makeSUT(authenticatedClient: emptyClient).fetchContinueWatching()
        #expect(emptyItems.isEmpty)
    }

    @Test("updateName sends PATCH /api/v1/me with JSON body")
    func updateNameSendsPatchAndReturnsUser() async throws {
        let authenticatedClient = MockHTTPClient { request in
            let response = makeResponse(url: request.url, statusCode: 200)
            return (Self.mockUserJSON(displayName: "Updated Alice"), response)
        }
        let sut = makeSUT(authenticatedClient: authenticatedClient)

        let updatedUser = try await sut.updateName("Updated Alice")

        #expect(updatedUser.name == "Updated Alice")
        let request = try #require(await authenticatedClient.receivedRequests.first)
        #expect(request.url?.path() == "/api/v1/me")
        #expect(request.httpMethod == "PATCH")
        let body = try #require(request.httpBody)
        let payload = try JSONDecoder().decode([String: String].self, from: body)
        #expect(payload == ["displayName": "Updated Alice"])
    }

    @Test("uploadAvatar sends PUT multipart form-data with field name 'file'")
    func uploadAvatarSendsMultipartWithFileField() async throws {
        let authenticatedClient = MockHTTPClient { request in
            let response = makeResponse(url: request.url, statusCode: 200)
            return (Self.mockUserJSON(avatarPath: "/files/avatars/avatar-new.jpg"), response)
        }
        let sut = makeSUT(authenticatedClient: authenticatedClient)
        let imageBytes = Data([0xFF, 0xD8, 0xFF, 0xE0])

        let uploadTask = sut.uploadAvatar(data: imageBytes, filename: "avatar.jpg", mimeType: "image/jpeg")
        let updatedUser = try await uploadTask.value

        #expect(updatedUser.avatarURL?.absoluteString == "https://example.test/files/avatars/avatar-new.jpg")

        let request = try #require(await authenticatedClient.receivedRequests.first)
        #expect(request.url?.path() == "/api/v1/me/avatar")
        #expect(request.httpMethod == "PUT")
        let contentType = try #require(request.value(forHTTPHeaderField: "Content-Type"))
        #expect(contentType.hasPrefix("multipart/form-data; boundary="))

        let uploadBody = try #require(await authenticatedClient.receivedUploadBodies.first)
        #expect(uploadBody.range(of: Data("name=\"file\"".utf8)) != nil)
        #expect(uploadBody.range(of: Data("filename=\"avatar.jpg\"".utf8)) != nil)
        #expect(uploadBody.range(of: Data("Content-Type: image/jpeg".utf8)) != nil)
    }

    @Test("deleteAvatar sends DELETE /api/v1/me/avatar and returns nil avatarURL")
    func deleteAvatarClearsAvatarURL() async throws {
        let authenticatedClient = MockHTTPClient { request in
            let response = makeResponse(url: request.url, statusCode: 200)
            return (Self.mockUserJSON(avatarPath: nil), response)
        }
        let sut = makeSUT(authenticatedClient: authenticatedClient)

        let updatedUser = try await sut.deleteAvatar()

        #expect(updatedUser.avatarURL == nil)
        let request = try #require(await authenticatedClient.receivedRequests.first)
        #expect(request.url?.path() == "/api/v1/me/avatar")
        #expect(request.httpMethod == "DELETE")
    }
}

private extension ProfileRepositoryTests {
    func makeSUT(authenticatedClient: any HTTPClient) -> ProfileRepository {
        let publicClient = MockHTTPClient { _ in
            Issue.record("Profile endpoints must use authenticatedClient")
            throw CancellationError()
        }
        let apiClient = APIClient(
            baseURL: URL(string: "https://example.test/")!,
            publicClient: publicClient,
            authenticatedClient: authenticatedClient
        )
        return ProfileRepository(apiClient: apiClient)
    }

    func makeResponse(url: URL?, statusCode: Int) -> HTTPURLResponse {
        HTTPURLResponse(
            url: url ?? URL(string: "https://example.test/")!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
    }

    static func mockUserJSON(
        displayName: String = "Alice",
        avatarPath: String? = "https://example.test/files/avatars/avatar-1.jpg"
    ) -> Data {
        let avatarJSON = avatarPath.map { "\"\($0)\"" } ?? "null"
        return Data("""
        {
          "id": "00000000-0000-4000-8000-000000000003",
          "email": "alice@learnly.test",
          "displayName": "\(displayName)",
          "avatarUrl": \(avatarJSON),
          "hasPassword": true,
          "githubLinked": true,
          "createdAt": "2026-10-15T09:00:00Z"
        }
        """.utf8)
    }

    static let mockProgressJSON = Data("""
    [
      {
        "lessonId": "00000000-0000-4000-8000-000000001001",
        "lessonTitle": "@State and @Binding",
        "lessonPosition": 3,
        "durationSec": 420,
        "hlsUrl": "https://example.test/hls/master.m3u8",
        "courseId": "00000000-0000-4000-8000-000000000101",
        "courseTitle": "SwiftUI Basics",
        "coverUrl": "/files/covers/cover.jpg",
        "positionSec": 125,
        "completed": false,
        "updatedAt": "2026-12-01T12:45:00Z"
      },
      {
        "lessonId": "00000000-0000-4000-8000-000000001002",
        "lessonTitle": "Property Wrappers",
        "lessonPosition": 2,
        "durationSec": 300,
        "hlsUrl": null,
        "courseId": "00000000-0000-4000-8000-000000000101",
        "courseTitle": "SwiftUI Basics",
        "coverUrl": null,
        "positionSec": 150,
        "completed": true,
        "updatedAt": "2026-12-01T11:00:00Z"
      }
    ]
    """.utf8)
}
