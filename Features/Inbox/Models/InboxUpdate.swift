//
//  InboxUpdate.swift
//  Dacite-UI
//
//  The body of PUT /inbox/update. Nil fields are left out of the JSON, so the backend leaves them unchanged.
//

import Foundation

struct InboxUpdate: Encodable {
    let id: Int
    var title: String?
    var description: String?
    var deadline: Date?
    var read: Date?
}
