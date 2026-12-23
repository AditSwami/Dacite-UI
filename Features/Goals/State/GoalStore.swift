//
//  GoalStore.swift
//  Dacite-UI
//
//  The user's goals as the backend sent them, plus what's worked out from their tasks:
//  done/total, pace and the short name used on chips.
//

import Foundation
import Observation

@Observable @MainActor
final class GoalStore {
    /// Tasks done and in total for one goal.
    struct TaskCounts: Hashable {
        var done = 0
        var total = 0
    }

    private(set) var goals: [Goal] = []
    /// Task counts per goal. Goals missing here count as 0/0.
    private(set) var taskCounts: [Goal.ID: TaskCounts] = [:]

    private(set) var errorMessage: String?
    private let repo: GoalRepository

    init(repo: GoalRepository) {
        self.repo = repo
    }

    // MARK: - Loading

    func getAll() async {
        do {
            goals = try await repo.getAll()
            errorMessage = nil
        } catch {
            errorMessage = ErrorMessages.text(for: error, in: .general)
        }
    }

    // MARK: - Per goal

    func done(_ goal: Goal) -> Int { taskCounts[goal.id]?.done ?? 0 }

    func total(_ goal: Goal) -> Int { taskCounts[goal.id]?.total ?? 0 }

    func progress(_ goal: Goal) -> Double {
        let total = total(goal)
        return total == 0 ? 0 : Double(done(goal)) / Double(total)
    }

    func isOnPace(_ goal: Goal) -> Bool {
        // TODO(Adit): true when the goal finishes by its deadline at its current pace
        // (the old model compared a projected finish date with the due date). Placeholder: always on pace.
        true
    }

    /// One or two words for chips ("Dacite", "Yoopa").
    func shortName(_ goal: Goal) -> String {
        // TODO(Adit): decide how a short name is made (the backend has no field for it). Placeholder: the title.
        goal.title
    }
}
