//
//  GoalTabs.swift
//  Dacite-UI
//
//  "All" plus one tab per goal, above the inbox list. Picks InboxStore's goal filter (nil = All).
//

import SwiftUI

struct GoalTabs: View {
    let goals: [String]
    @Binding var selection: String?

    /// List section headers sit inset from the card edge by this much; pulling back aligns the tabs.
    private let cardInset: CGFloat = 16

    var body: some View {
        FilterChips(options: [.init(id: nil, title: "All")] + goals.map { .init(id: $0, title: $0) },
                    selection: $selection)
            .textCase(nil)
            .padding(.leading, -cardInset)
            .padding(.bottom, 8)
    }
}
