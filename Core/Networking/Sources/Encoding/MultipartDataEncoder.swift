//
//  MultipartDataEncoder.swift
//  Networking
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation
import NetworkingInterface

public struct MultipartDataEncoder: ParameterEncoder {
    public let boundary: String

    public init(boundary: String = "Boundary-\(UUID().uuidString)") {
        self.boundary = boundary
    }

    public func encode(_ parts: [MultipartData], into request: inout URLRequest) {
        let crlf = "\r\n"
        var body = Data()

        for part in parts {
            body.append(Data("--\(boundary)\(crlf)".utf8))

            var disposition = "Content-Disposition: form-data; name=\"\(part.name)\""
            if let filename = part.filename {
                disposition += "; filename=\"\(filename)\""
            }
            body.append(Data("\(disposition)\(crlf)".utf8))

            if let mimeType = part.mimeType {
                body.append(Data("Content-Type: \(mimeType)\(crlf)".utf8))
            }

            body.append(Data(crlf.utf8))
            body.append(part.data)
            body.append(Data(crlf.utf8))
        }

        body.append(Data("--\(boundary)--\(crlf)".utf8))

        request.httpBody = body
        request.setValue(
            "multipart/form-data; boundary=\(boundary)",
            forHTTPHeaderField: "Content-Type"
        )
    }
}
