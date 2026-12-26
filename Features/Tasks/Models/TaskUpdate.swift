//
//  TaskUpdate.swift
//  Dacite-UI
//
//  The body of PUT /tasks/update. Nil fields are left out of the JSON, so the backend leaves them unchanged.
//

import Foundation

struct TaskUpdate: Encodable {
    let id: Int
    var title: String?
    var description: String?
    var status: Bool?
    var deadline: Date?
}
