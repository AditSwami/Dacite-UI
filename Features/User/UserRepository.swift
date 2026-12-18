//
//  UserRepository.swift
//  Dacite-UI
//
//  The user endpoints. No state lives here: it only talks to the server.
//

import Foundation

private struct Credentials: Encodable {
    let username: String
    let password: String
}

private struct UserUpdate: Encodable {
    let username: String
}

struct UserRepository {
    let client: APIClient

    func signIn(username: String, password: String) async throws -> AuthResponse {
        // Must be POST: Apple's URLSession refuses to send a GET that has a body.
        try await client.send("users/get", method: .post, body: Credentials(username: username, password: password))
    }

    func signUp(username: String, password: String) async throws -> AuthResponse {
        try await client.send("users/create", method: .post, body: Credentials(username: username, password: password))
    }

    func update(username: String) async throws -> User {
        // Send only the fields that change.
        try await client.send("users/update", method: .put, body: UserUpdate(username: username))
    }
}
