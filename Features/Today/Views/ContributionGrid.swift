//
//  ContributionGrid.swift
//  Dacite-UI
//
//  The heat map: one column per week, one row per weekday (Sunday on top), no labels.
//  Cells are sized from the width it's given, so the grid always fills the card exactly.
//

import SwiftUI

struct ContributionGrid: View {
    let weeks: [[ContributionDay]]

    @State private var width: CGFloat = 0
    private let gap: CGFloat = 3

    var body: some View {
        let cell = cellSize
        HStack(spacing: gap) {
            ForEach(weeks.indices, id: \.self) { column in
                VStack(spacing: gap) {
                    ForEach(weeks[column]) { day in
                        HeatCell(level: day.level, size: cell, isHighlighted: day.isToday)
                            .opacity(day.isFuture ? 0.35 : 1)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: cell * 7 + gap * 6)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .accessibilityElement(children: .ignore)
    }

    private var cellSize: CGFloat {
        let columns = CGFloat(max(weeks.count, 1))
        guard width > 0 else { return 12 }
        return max(4, (width - gap * (columns - 1)) / columns)
    }
}
