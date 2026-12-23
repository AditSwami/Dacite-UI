//
//  ContributionCard.swift
//  Dacite-UI
//
//  Goal chips ("All", "Dacite", "Yoopa"…) above the heat map. The chips pick ContributionStore's
//  goal filter; the goals and their short names come from GoalStore.
//

import SwiftUI

struct ContributionCard: View {
    @Environment(ContributionStore.self) private var store
    @Environment(GoalStore.self) private var goals

    var body: some View {
        @Bindable var store = store
        VStack(alignment: .leading, spacing: 16) {
            FilterChips(options: [.init(id: nil, title: "All")] + goals.goals.map { .init(id: $0.id, title: goals.shortName($0)) },
                        selection: $store.goalFilter)
            if store.days.isEmpty, let reason = store.errorMessage {
                FrostedPlaceholder(message: ErrorMessages.contributionsUnavailable, detail: reason) {
                    ContributionGrid(days: ContributionDay.samples)
                }
            } else {
                ContributionGrid(days: store.days)
                if let message = store.errorMessage {
                    MessageLabel(text: message)
                        .font(.footnote)
                }
            }

        }
        .animation(.snappy, value: store.goalFilter)
        .task(id: store.goalFilter) { await store.load() }
    }
}
