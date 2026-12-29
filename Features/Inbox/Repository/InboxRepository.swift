//
//  InboxRepository.swift
//  Dacite-UI
//
//  The inbox endpoints. The backend reads the user from the token, so no user id is passed.
//

import Foundation

struct InboxRepository {
    let client: APIClient

    /// GET /inbox/getAll: every suggestion waiting for review, newest first.
    func getAll() async throws -> [InboxItem] {
        try await client.send("inbox/getAll")
    }
    
    /// POST /inbox/create. The backend refuses it once the inbox holds 10.
    func createMessage(message: InboxCreate) async throws -> InboxItem {
        try await client.send("inbox/create", method: .post, body: message)
    }
    
    /// GET /inbox/get/{message_id}.
    func getMessage(_ id: String) async throws -> InboxItem {
        try await client.send(segments: ["inbox", "get", id])
    }

    /// PUT /inbox/update. Only the values passed in change, so `read` can't be cleared here: see `markUnread`.
    func update(id: Int, title: String? = nil, description: String? = nil,
                deadline: Date? = nil, read: Date? = nil) async throws -> InboxItem {
        try await client.send("inbox/update", method: .put,
                              body: InboxUpdate(id: id, title: title, description: description,
                                                deadline: deadline, read: read))
    }

    /// POST /inbox/accept. The backend makes a task from the values sent, deletes the suggestion, and answers with the task.
    func accept(_ item: InboxItem) async throws -> GoalTask {
        try await client.send("inbox/accept", method: .post, body: item)
    }

    /// POST /inbox/markUnread/{message_id}. The backend answers `null`, or an error.
    func markUnread(id: Int) async throws {
        let _: Bool? = try await client.send("inbox/markUnread/\(id)", method: .post)
    }

    /// DELETE /inbox/delete/{message_id}. The backend answers `true`, or an error.
    @discardableResult
    func delete(id: Int) async throws -> Bool {
        try await client.send("inbox/delete/\(id)", method: .delete)
    }
}
