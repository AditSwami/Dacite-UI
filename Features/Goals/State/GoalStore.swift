//
//  GoalStore.swift
//  Dacite-UI
//
//  The user's goals.
//

import Foundation
import Observation

@Observable @MainActor
final class GoalStore {
    private(set) var goals: [GoalSummary]

    init(goals: [GoalSummary]) {
        self.goals = goals
    }
}
