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
            // The pinned header has no fill of its own, so rows would show through it. Its vertical insets
            // become padding so the fill covers them. The fill also reaches past the side margins to the screen
            // edges, and 10 points up, over the strip the list leaves between the top bar and the pinned header.
            .listRowInsets(.vertical, 0)
            .padding(.top, 10)
            .padding(.bottom, 18)
            .background(Theme.background.padding(.horizontal, -20).padding(.top, -10))
    }
}
