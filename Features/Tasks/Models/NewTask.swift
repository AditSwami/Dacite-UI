//
//  NewTask.swift
//  Dacite-UI
//
//  The body of POST /tasks/create. Matches the backend's `TaskCreate`.
//

import Foundation

struct NewTask: Encodable {
    let gid: Int
    let title: String
    let description: String?
    let deadline: Date
    let status: Bool
}
