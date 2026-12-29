//
//  GoalStatus.swift
//  Dacite-UI
//
//  Where a goal stands. Matches the backend's `GoalStatus`.
//

enum GoalStatus: String, Codable {
    case queued, active, closed
}
