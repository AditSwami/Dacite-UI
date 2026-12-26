//
//  GoalTaskGroup.swift
//  Dacite-UI
//
//  One section of a goal's tasks ("Today", "Tomorrow", "30+ days") and the tasks due in it.
//  Worked out by TaskStore, not sent by the backend.
//

struct GoalTaskGroup: Identifiable, Hashable {
    let title: String
    var tasks: [GoalTask]

    var id: String { title }
}
