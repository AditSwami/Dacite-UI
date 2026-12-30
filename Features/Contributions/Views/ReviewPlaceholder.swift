//
//  ReviewPlaceholder.swift
//  Dacite-UI
//
//  What a week's page shows without numbers: loading, why it couldn't load, or that there are no goals.
//

import SwiftUI

struct ReviewPlaceholder: View {
    @Environment(ContributionStore.self) private var store
    /// One of `ContributionStore.reviewWeeks`.
    let week: Int
    /// True once the week has loaded, so it's here because there are no goals.
    let isLoaded: Bool

    var body: some View {
        if isLoaded {
            ContentUnavailableView("No goals yet", systemImage: "target",
                                   description: Text("Add a goal on Today to see your week here."))
        } else if week == store.reviewWeek, let message = store.reviewErrorMessage {
            ContentUnavailableView {
                Label("Couldn’t load this week", systemImage: "exclamationmark.triangle")
            } description: {
                Text(message)
            } actions: {
                Button("Try Again") {
                    Task { await store.loadReviewWeek() }
                }
                .buttonStyle(.glass)
            }
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
