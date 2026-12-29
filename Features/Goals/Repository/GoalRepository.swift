//
//  GoalRepository.swift
//  Dacite-UI
//
//  Created by Adit Swami on 12/20/26.
//
//  The goals endpoints. The backend reads the user from the token, so no user id is passed.
//

import Foundation

struct GoalRepository {
    let client: APIClient

    /// GET /goals/getall: every goal of the signed-in user.
    func getAll() async throws -> [Goal] {
        try await client.send("goals/getall")
    }

    /// GET /goals/get/{goal_id}.
    func get(id: Int) async throws -> Goal {
        try await client.send("goals/get/\(id)")
    }

    /// POST /goals/create.
    func create(title: String, description: String, deadline: Date, status: GoalStatus) async throws -> Goal {
        try await client.send("goals/create", method: .post,
                              body: NewGoal(title: title, description: description, deadline: deadline, status: status))
    }

    /// PUT /goals/update. Only the values passed in change.
    func update(id: Int, title: String? = nil, description: String? = nil,
                deadline: Date? = nil, status: GoalStatus? = nil) async throws -> Goal {
        try await client.send("goals/update", method: .put,
                              body: GoalUpdate(id: id, title: title, description: description,
                                               deadline: deadline, status: status))
    }

    /// DELETE /goals/delete/{goal_id}. The backend answers `true`, or an error.
    @discardableResult
    func delete(id: Int) async throws -> Bool {
        try await client.send("goals/delete/\(id)", method: .delete)
    }
}
