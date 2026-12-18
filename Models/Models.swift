//
//  Models.swift
//  MyApp
//
//  Created by Adit Swami on 12/16/26.
//
//
// Represents all the models that will be used throughout the app.

struct User: Codable, Identifiable, Hashable{
    let id: UUID
    var username: String
    let created_at: Date
    var updated_at: Date
}

struct Goal: Codable, Identifiable, Hashable {
    let id: UUID
    var title: String
    var description: String
    var deadline: Date
    var status: GoalStatus
    let created_at: Date
    var updated_at: Date
}

enum GoalStatus: String, Codable{
    case active
    case queued
    case closed
}

struct Task: Codable, Hashable, Identifiable{
    let id: UUID
    var gid: UUID
    var title: String
    var description: String
    var status: TaskStatus
    var deadline: Date
    var created_at: Date
    var updated_at: Date
}

enum TaskStatus: String, Codable{
    case open
    case in_review = "in-review"
    case closed
}

struct Monthlog: Codable, Hashable{
    var densities= List[Dictionary<String, Int>]
}

struct GoalLog: Codable, Identifiable, Hashable{
    let id: UUID
    var densities= List[Dictionary<String, Int>]
}
