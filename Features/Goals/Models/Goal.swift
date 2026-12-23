//
//  Goal.swift
//  Dacite-UI
//
//  Created by Adit Swami on 12/19/26.
//
//  A goal exactly as the backend sends it (`GoalPublic`). Anything worked out from tasks
//  (done/total, pace, short name) lives in GoalStore, not here.
//

import Foundation

struct Goal: Identifiable, Hashable, Codable {
    let id: Int
    var title: String
    var description: String
    var deadline: Date
    var status: GoalStatus
    let createdAt: Date
    var updatedAt: Date
}

/// Matches the backend's `GoalStatus`.
enum GoalStatus: String, Codable {
    case queued, active, closed
}
