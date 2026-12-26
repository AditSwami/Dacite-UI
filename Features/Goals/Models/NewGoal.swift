//
//  NewGoal.swift
//  Dacite-UI
//
//  The body of POST /goals/create. Matches the backend's `GoalBase`.
//

import Foundation

struct NewGoal: Encodable {
    let title: String
    let description: String
    let deadline: Date
    let status: GoalStatus
}
