//
//  AuthResponse.swift
//  Dacite-UI
//

import Foundation

/// Matches the backend's `UserAuth`: the user fields plus `access_token` in one JSON object.
/// Decodes a `User` from that object and pulls the token out beside it, so the token
/// never sits on `User`.
struct AuthResponse: Decodable {
    let user: User
    let accessToken: String

    private enum CodingKeys: String, CodingKey { case accessToken }

    init(from decoder: Decoder) throws {
        user = try User(from: decoder)
        accessToken = try decoder.container(keyedBy: CodingKeys.self).decode(String.self, forKey: .accessToken)
    }
}
