//
//  ProfileEndpoint.swift
//  Learnly
//
//  Created by Kirill Pukhov on 07.12.2026.
//

import Foundation
import NetworkingInterface

public enum ProfileEndpoint: Endpoint {
    case profile
    case progress
    case changeName(ChangeNameRequestDTO)
    case uploadAvatar(data: Data, filename: String = "avatar.jpg", mimeType: String = "image/jpeg")
    case deleteAvatar
    case publicProfile(String)

    // MARK: - Endpoint

    public var path: String {
        switch self {
        case .profile, .changeName:
            return "api/v1/me"
        case .progress:
            return "api/v1/me/progress"
        case .uploadAvatar, .deleteAvatar:
            return "api/v1/me/avatar"
        case .publicProfile(let profileID):
            return "api/v1/profiles/\(profileID)"
        }
    }

    public var method: HTTPMethod {
        switch self {
        case .profile, .progress, .publicProfile:
            return .get
        case .changeName:
            return .patch
        case .uploadAvatar:
            return .put
        case .deleteAvatar:
            return .delete
        }
    }

    public var body: RequestBody? {
        switch self {
        case .profile, .progress, .deleteAvatar, .publicProfile:
            return nil
        case .changeName(let dto):
            return .json(parameters: dto)
        case .uploadAvatar(let data, let filename, let mimeType):
            return .multipart(parts: [
                MultipartData(name: "file", filename: filename, mimeType: mimeType, data: data)
            ])
        }
    }

    public var requiresAuth: Bool {
        true
    }
}
