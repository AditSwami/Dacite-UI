//
//  GoalTask.swift
//  Dacite-UI
//

import Foundation

struct GoalTask: Identifiable, Hashable, Codable {
    let id: Int
    var title: String
    var deadline: Date
    var description: String?
    var status: Bool
    let createdAt: Date
}
