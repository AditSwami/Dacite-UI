//
//  ContributionCard.swift
//  Dacite-UI
//
//  Goal chips ("All", "Dacite", "Yoopa"…) above the heat map. The chips pick ContributionStore's
//  goal filter; the goals themselves come from whoever shows the card.
//

import SwiftUI

struct ContributionCard: View {
    @Environment(ContributionStore.self) private var store
    let goals: [GoalSummary]

    var body: some View {
        @Bindable var store = store
        VStack(alignment: .leading, spacing: 16) {
            FilterChips(options: [.init(id: nil, title: "All")] + goals.map { .init(id: $0.id, title: $0.shortName) },
                        selection: $store.goalFilter)
            ContributionGrid()
                .accessibilityLabel("\(store.totalShown) tasks completed in the \(store.caption.lowercased())")
            if let message = store.errorMessage {
                MessageLabel(text: message)
                    .font(.footnote)
            }
        }
        .animation(.snappy, value: store.goalFilter)
        .task(id: store.goalFilter) { await store.load() }
    }
}
