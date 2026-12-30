//
//  UserRepository.swift
//  Dacite-UI
//
//  The user endpoints. No state and no decisions: it only sends and receives.
//

import Foundation

struct UserRepository {
    let client: APIClient

    /// GET users/get/{username}/{password}. The backend takes the credentials in the path.
    func signIn(username: String, password: String) async throws -> AuthResponse {
        try await client.send(segments: ["users", "get", username, password], auth: .none)
    }

    /// GET users/get. Sends the refresh token and gets back the user with new tokens.
    func refreshSession() async throws -> AuthResponse {
        try await client.send("users/get", auth: .refresh)
    }

    func signUp(username: String, password: String) async throws -> AuthResponse {
        try await client.send("users/create", method: .post, body: Credentials(username: username, password: password),
                              auth: .none)
    }

    func update(username: String) async throws -> User {
        try await client.send("users/update", method: .put, body: UserUpdate(username: username))
    }

    func update(password: String) async throws -> User {
        try await client.send("users/update", method: .put, body: UserUpdate(password: password))
    }
}
