//
//  GoalTaskGroup.swift
//  Dacite-UI
//
//  One stretch of a goal's timeline ("Today", "Tomorrow", "30+ days") and the tasks due in it.
//  Worked out by TaskStore, not sent by the backend.
//

struct GoalTaskGroup: Identifiable, Hashable {
    let title: String
    var tasks: [GoalTask]

    var id: String { title }
}
