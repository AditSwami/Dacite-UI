//
//  RemovedTask.swift
//  Dacite-UI
//
//  A task that was just completed or deleted, kept so it can be put back.
//

import Foundation

struct RemovedTask: Identifiable, Hashable {
    /// Its own id, not the task's: undoing and removing the same task again makes a new one.
    let id = UUID()
    let task: GoalTask
    let removal: TaskRemoval
    let removedAt = Date.now
    /// The request that completed or deleted it, so undoing can wait for its answer: the day that was logged,
    /// or nil for a deletion.
    var request: Task<ContributionDay?, Error>?
    /// The server is being told to undo it.
    var isUndoing = false
    /// Finishing the goal ended Undo before the task request settled.
    var endedForGoalFinish = false
    /// The time left to undo it. Cancelling ends that time early.
    var wait: Task<Void, Error>?

    var canUndo: Bool { !isUndoing && !endedForGoalFinish }
}
