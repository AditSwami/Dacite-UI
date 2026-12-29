//
//  UserStatsRow.swift
//  Dacite-UI
//
//  Four stat tiles, two by two: goals and tasks completed, active goals and ongoing tasks. Reads UserStore.
//

import SwiftUI

struct UserStatsRow: View {
    @Environment(UserStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Grid(horizontalSpacing: 12, verticalSpacing: 12) {
                GridRow {
                    StatTile(value: store.stats?.goalsCompleted, label: "Goals completed")
                    StatTile(value: store.stats?.tasksCompleted, label: "Tasks completed")
                }
                GridRow {
                    StatTile(value: store.stats?.activeGoals, label: "Active goals", total: GoalStore.capacity)
                    StatTile(value: store.stats?.ongoingTasks, label: "Ongoing tasks")
                }
            }
            if let error = store.statsError {
                MessageLabel(text: error).font(.footnote)
            }
        }
    }
}
