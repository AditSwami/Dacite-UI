//
//  User.swift
//  Dacite-UI
//
//  Created by Adit Swami on 12/17/26.
//

import Foundation

/// Matches the backend's `UserPublic`. The API sends no id, so the username identifies the user.
struct User: Codable, Identifiable, Hashable {
    var username: String
    let createdAt: Date
    var updatedAt: Date

    var id: String { username }
}

/// Matches the backend's `UserAuth`: the user fields plus `access_token` in one JSON object.
/// This decodes a `User` from that object and pulls the token out beside it, so the token
/// goes to the Keychain and never sits on `User`.
struct AuthResponse: Decodable {
    let user: User
    let accessToken: String

    private enum CodingKeys: String, CodingKey { case accessToken }

    init(from decoder: Decoder) throws {
        user = try User(from: decoder)
        accessToken = try decoder.container(keyedBy: CodingKeys.self).decode(String.self, forKey: .accessToken)
    }
}
