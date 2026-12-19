//
//  User.swift
//  Dacite-UI
//
//  Created by Adit Swami on 12/17/26.
//

import Foundation

/// Matches the backend's `UserPublic`. The API sends no id, so the username identifies the user.
struct User: Codable, Hashable {
    var username: String
    let createdAt: Date
    var updatedAt: Date
    let goalsCompleted: Int
    let tasksCompleted: Int
}
