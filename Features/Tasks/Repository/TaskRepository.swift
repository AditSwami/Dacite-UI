//
//  TaskRepository.swift
//  Dacite-UI
//
//  Created by Adit Swami on 12/23/26.
//
//  The tasks endpoints. The backend reads the user from the token, so no user id is passed.
//

import Foundation

struct TaskRepository {
    let client: APIClient

    /// GET /tasks/get/todays: tasks due from `start` up to, but not including, `end`. The backend can't know
    /// which day it is here, so it's told. Sent in UTC.
    func getTodaysTasks(from start: Date, to end: Date) async throws -> [GoalTask] {
        try await client.send("tasks/get/todays", query: [URLQueryItem(name: "start", value: start.ISO8601Format()),
                                                          URLQueryItem(name: "end", value: end.ISO8601Format())])
    }

    /// GET /tasks/get/forGoal/{gid}: every task of one goal.
    func getGoalsTasks(gid: Int) async throws -> [GoalTask] {
        try await client.send("tasks/get/forGoal/\(gid)")
    }

    /// POST /tasks/create.
    func create(gid: Int, title: String, description: String? = nil, deadline: Date) async throws -> GoalTask {
        try await client.send("tasks/create", method: .post,
                              body: NewTask(gid: gid, title: title, description: description, deadline: deadline, status: false))
    }

    /// PUT /tasks/update. Only the values passed in change.
    func update(id: Int, title: String? = nil, description: String? = nil,
                status: Bool? = nil, deadline: Date? = nil) async throws -> GoalTask {
        try await client.send("tasks/update", method: .put,
                              body: TaskUpdate(id: id, title: title, description: description,
                                               status: status, deadline: deadline))
    }

    /// POST /tasks/complete/{task_id}. The backend logs the task, marks it done, and answers with the day
    /// it was logged under and a count of 1. It can be undone until the backend deletes it for good (5 minutes).
    /// The phone's time zone is sent so that day is the one it is here.
    func complete(id: Int) async throws -> ContributionDay {
        try await client.send("tasks/complete/\(id)", method: .post,
                              query: [URLQueryItem(name: "timezone", value: TimeZone.current.identifier)])
    }

    /// PUT /tasks/undoComplete/{tid}. The backend removes the log and answers with the task, not done again.
    /// Fails if the task was never completed on the server.
    func undoComplete(id: Int) async throws -> GoalTask {
        try await client.send("tasks/undoComplete/\(id)", method: .put)
    }

    /// DELETE /tasks/delete/{tid}. The backend answers `true`, or an error.
    @discardableResult
    func delete(id: Int) async throws -> Bool {
        try await client.send("tasks/delete/\(id)", method: .delete)
    }
}
