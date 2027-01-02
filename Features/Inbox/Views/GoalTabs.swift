//
//  GoalTabs.swift
//  Dacite-UI
//
//  "All" plus one tab per goal, above the inbox list. Picks InboxStore's goal filter (nil = All).
//

import SwiftUI

struct GoalTabs: View {
    @Environment(GoalStore.self) private var goals
    @Binding var selection: Goal.ID?

    var body: some View {
        FilterChips(options: [.init(id: nil, title: "All")] + goals.goals.map { .init(id: $0.id, title: goals.shortName($0)) },
                    selection: $selection)
            .textCase(nil)
            .padding(.bottom, 8)
    }
}
