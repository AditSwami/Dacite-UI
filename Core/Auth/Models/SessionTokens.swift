//
//  SessionTokens.swift
//  Dacite-UI
//
//  The two tokens in the backend's `UserAuth`. Renewing a session reads only these and skips the user.
//

struct SessionTokens: Decodable {
    let accessToken: String
    let refreshToken: String?
}
