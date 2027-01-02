//
//  GoalTask.swift
//  Dacite-UI
//

import Foundation

struct GoalTask: Identifiable, Hashable, Codable {
    let id: Int
    /// The goal it belongs to.
    let gid: Int
    var parentId: Int?
    var title: String
    var deadline: Date
    var description: String?
    var status: Bool
    let createdAt: Date
    /// When it was completed (`status` is true) or deleted (`status` is false). Nil if neither. The backend
    /// removes the task for good 5 minutes later.
    var removedAt: Date?
}
