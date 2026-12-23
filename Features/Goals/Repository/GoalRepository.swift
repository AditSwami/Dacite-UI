//
//  GoalRepository.swift
//  Dacite-UI
//
//  Created by Adit Swami on 12/20/26.
//
//  The goals endpoints. The backend reads the user from the token, so no user id is passed.
//

struct GoalRepository {
    let client: APIClient

    /// GET /goals/getall: every goal of the signed-in user.
    func getAll() async throws -> [Goal] {
        try await client.send("goals/getall")
    }
}
