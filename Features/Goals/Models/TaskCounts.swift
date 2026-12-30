//
//  TaskCounts.swift
//  Dacite-UI
//
//  Tasks done and still open for one goal. Put together by SessionCoordinator: done from the goal, open from its tasks.
//

struct TaskCounts: Hashable {
    let done: Int
    let open: Int

    var total: Int { done + open }
    var progress: Double { total == 0 ? 0 : Double(done) / Double(total) }
}
