//
//  ProfileEndpoint.swift
//  Learnly
//
//  Created by Kirill Pukhov on 07.12.2026.
//

import Foundation

public enum ProfileEndpoint: Endpoint {
    case profile
    case changeName(ChangeNameRequestDTO)
    case uploadAvatar(Data)
    case deleteAvatar
    case publicProfile(String)

    public var path: String {
        switch self {
        case .profile, .changeName:
            return "api/v1/me"
        case .uploadAvatar, .deleteAvatar:
            return "api/v1/me/avatar"
        case .publicProfile(let profileID):
            return "api/v1/profiles/\(profileID)"
        }
    }

    public var method: HTTPMethod {
        switch self {
        case .profile, .publicProfile:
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
        case .profile, .deleteAvatar, .publicProfile: return nil
        case .changeName(let dto): return .json(parameters: dto)
        case .uploadAvatar(let data):
            return .multipart(parts: [
                MultipartData(name: "avatar", filename: "avatar.jpg", mimeType: "image/jpeg", data: data)
            ])
        }
    }

    public var requiresAuth: Bool {
        switch self {
        case .profile, .changeName, .uploadAvatar, .deleteAvatar: true
        case .publicProfile: false
        }
    }
}
