//
//  AuthResponse.swift
//  Dacite-UI
//

import Foundation

/// Matches the backend's `UserAuth`: the user fields plus its tokens in one JSON object.
/// Decodes a `User` from that object and pulls the tokens out beside it, so they
/// never sit on `User`.
struct AuthResponse: Decodable {
    let user: User
    let accessToken: String
    /// Optional on the backend too.
    let refreshToken: String?

    private enum CodingKeys: String, CodingKey { case accessToken, refreshToken }

    init(from decoder: Decoder) throws {
        user = try User(from: decoder)
        let tokens = try decoder.container(keyedBy: CodingKeys.self)
        accessToken = try tokens.decode(String.self, forKey: .accessToken)
        refreshToken = try tokens.decodeIfPresent(String.self, forKey: .refreshToken)
    }
}
