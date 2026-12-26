//
//  GoalUpdate.swift
//  Dacite-UI
//
//  The body of PUT /goals/update. Nil fields are left out of the JSON, so the backend leaves them unchanged.
//

import Foundation

struct GoalUpdate: Encodable {
    let id: Int
    var title: String?
    var description: String?
    var deadline: Date?
    var status: GoalStatus?
}
