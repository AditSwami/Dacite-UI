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

    /// PUT /inbox/update. Only the values passed in change, so a read message can't be made unread.
    func update(id: Int, title: String? = nil, description: String? = nil,
                deadline: Date? = nil, read: Date? = nil) async throws -> InboxItem {
        try await client.send("inbox/update", method: .put,
                              body: InboxUpdate(id: id, title: title, description: description,
                                                deadline: deadline, read: read))
    }

    /// DELETE /inbox/delete/{message_id}. The backend answers `true`, or an error.
    @discardableResult
    func delete(id: Int) async throws -> Bool {
        try await client.send("inbox/delete/\(id)", method: .delete)
    }
}
