//
//  Models.swift
//  MyApp
//
//  Created by Adit Swami on 12/16/26.
//
//
// Represents all the models that will be used throughout the app.

import Foundation

struct Goal: Codable, Identifiable, Hashable {
    let id: UUID
    var title: String
    var description: String
    var deadline: Date
    var status: GoalStatus
    let createdAt: Date
    var updatedAt: Date
}

enum GoalStatus: String, Codable{
    case active
    case queued
    case closed
}

/// Named TaskItem, not Task: a type called Task hides Swift's `Task { }` for async work.
struct TaskItem: Codable, Hashable, Identifiable{
    let id: UUID
    var goalId: UUID
    var title: String
    var description: String
    var status: TaskStatus
    var deadline: Date
    let createdAt: Date
    var updatedAt: Date
}

enum TaskStatus: String, Codable{
    case open
    case inReview = "in-review"
    case closed
}

struct Monthlog: Codable, Hashable{
    var densities: [[String: Int]]
}

struct GoalLog: Codable, Identifiable, Hashable{
    let id: UUID
    var densities: [[String: Int]]
}
