//
//  UserRepository.swift
//  Dacite-UI
//
//  The user endpoints. No state and no decisions: it only sends and receives.
//

import Foundation

struct UserRepository {
    let client: APIClient

    /// POST users/login. The credentials go in the body, so they stay out of server logs.
    func signIn(username: String, password: String) async throws -> AuthResponse {
        try await client.send("users/login", method: .post, body: Credentials(username: username, password: password),
                              auth: .none)
    }

    /// POST users/get. Sends the refresh token and gets back the user with new tokens.
    func refreshSession() async throws -> AuthResponse {
        try await client.send("users/get", method: .post, auth: .refresh)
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

    /// GET users/stats.
    func stats() async throws -> UserStats {
        try await client.send("users/stats")
    }

    /// GET users/photo. Nil when there is none.
    func photo() async throws -> Data? {
        let reply: ProfilePhoto = try await client.send("users/photo")
        return reply.photo
    }

    /// PUT users/photo. Takes a JPEG and returns what the server saved.
    func update(photo: Data) async throws -> Data? {
        let reply: ProfilePhoto = try await client.send("users/photo", method: .put, body: ProfilePhoto(photo: photo))
        return reply.photo
    }

    /// DELETE users/photo. Succeeds when there was none too.
    func deletePhoto() async throws {
        let _: Bool = try await client.send("users/photo", method: .delete)
    }
}
