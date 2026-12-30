//
//  UserStatsRow.swift
//  Dacite-UI
//
//  Four stat tiles, two by two: goals and tasks completed, active goals and ongoing tasks.
//  Reads GoalStore, TaskStore and ContributionStore.
//

import SwiftUI

struct UserStatsRow: View {
    @Environment(GoalStore.self) private var goals
    @Environment(TaskStore.self) private var tasks
    @Environment(ContributionStore.self) private var contributions

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Grid(horizontalSpacing: 12, verticalSpacing: 12) {
                GridRow {
                    StatTile(value: goals.completedCount, label: "Goals completed")
                    StatTile(value: contributions.completedTotal, label: "Tasks completed")
                }
                GridRow {
                    StatTile(value: goals.activeCount, label: "Active goals", total: GoalStore.capacity)
                    StatTile(value: goals.hasLoaded ? tasks.ongoingCount(for: goals.goals) : nil, label: "Ongoing tasks")
                }
            }
            if let error = goals.errorMessage ?? contributions.errorMessage {
                MessageLabel(text: error).font(.footnote)
            }
        }
    }
}
