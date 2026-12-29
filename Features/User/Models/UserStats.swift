//
//  UserStats.swift
//  Dacite-UI
//
//  The signed-in user's goal and task totals, shown as tiles on the Profile tab. The reply from GET /users/stats.
//

struct UserStats: Decodable, Hashable {
    /// Goals that are closed.
    let goalsCompleted: Int
    /// Every task ever finished.
    let tasksCompleted: Int
    let activeGoals: Int
    /// Unfinished tasks of active goals.
    let ongoingTasks: Int
}
