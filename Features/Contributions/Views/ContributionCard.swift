//
//  ContributionCard.swift
//  Dacite-UI
//
//  The heat map card on Today, or a frosted sample map when the days couldn't be fetched.
//

import SwiftUI

struct ContributionCard: View {
    @Environment(ContributionStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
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
        .task { await store.load() }
    }
}
