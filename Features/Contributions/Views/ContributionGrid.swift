//
//  ContributionGrid.swift
//  Dacite-UI
//
//  The heat map: one column per week, one row per weekday (Sunday on top), month names above.
//  Cells are sized from the width it's given, so the grid always fills the card exactly.
//

import SwiftUI

struct ContributionGrid: View {
    @Environment(ContributionStore.self) private var store
    let days: [ContributionDay]

    @State private var width: CGFloat = 0
    private let gap: CGFloat = 3

    var body: some View {
        let cell = cellSize(columns: ContributionStore.weeksShown)
        VStack(alignment: .leading, spacing: 6) {
            ContributionMonths(days: days, cell: cell, gap: gap)
            // Seven rows, filled top to bottom, so each column is one week.
            LazyHGrid(rows: Array(repeating: GridItem(.fixed(cell), spacing: gap), count: 7), spacing: gap) {
                ForEach(days) { day in
                    HeatCell(level: store.level(day), size: cell, isHighlighted: store.isToday(day))
                        .opacity(store.isFuture(day) ? 0.35 : 1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: cell * 7 + gap * 6)
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .accessibilityElement(children: .ignore)
    }

    private func cellSize(columns: Int) -> CGFloat {
        let columns = CGFloat(max(columns, 1))
        guard width > 0 else { return 12 }
        return max(4, (width - gap * (columns - 1)) / columns)
    }
}
