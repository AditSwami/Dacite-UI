//
//  UserStatsRow.swift
//  Dacite-UI
//
//  Two stat tiles side by side: goals completed and tasks completed. Reads UserStore.
//

import SwiftUI

struct UserStatsRow: View {
    @Environment(UserStore.self) private var store

    var body: some View {
        HStack(spacing: 12) {
            StatTile(value: store.stats.goalsCompleted, label: "Goals completed")
            StatTile(value: store.stats.tasksCompleted, label: "Tasks completed")
        }
    }
}
