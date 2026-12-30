//
//  Goal.swift
//  Dacite-UI
//
//  Created by Adit Swami on 12/19/26.
//
//  A goal exactly as the backend sends it (`GoalPublic`). Anything worked out from it lives
//  elsewhere: pace and short name in GoalStore, done/total in SessionCoordinator.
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
    /// Every task ever completed for the goal, counted from the logs. Nil from a backend that doesn't send it yet;
    /// optional so an older backend doesn't break decoding every goal.
    var completedTasks: Int?
}
