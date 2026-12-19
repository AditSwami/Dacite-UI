//
//  ContributionCard.swift
//  Dacite-UI
//
//  Goal chips ("All", "Dacite", "Yoopa"…) above the heat map. The chips pick ContributionStore's filter.
//

import SwiftUI

struct ContributionCard: View {
    @Environment(ContributionStore.self) private var store

    var body: some View {
        @Bindable var store = store
        VStack(alignment: .leading, spacing: 16) {
            FilterChips(options: store.filters.map { .init(id: $0, title: store.title(for: $0)) },
                        selection: $store.filter)
            ContributionGrid(weeks: store.weeks)
                .accessibilityLabel("\(store.totalShown) tasks completed in the \(store.caption.lowercased())")
        }
        .animation(.snappy, value: store.filter)
    }
}
