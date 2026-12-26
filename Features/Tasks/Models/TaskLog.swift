//
//  TaskLog.swift
//  Dacite-UI
//
//  What the backend sends back when a task is completed (`Log`). The task itself is deleted.
//

import Foundation

struct TaskLog: Hashable, Codable {
    let gid: Int
    let tid: Int
    let creationTime: Date
    let completionTime: Date
}
