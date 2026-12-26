//
//  ContributionMonths.swift
//  Dacite-UI
//
//  The month names above the heat map, each starting over the week that holds the 1st of that month.
//

import SwiftUI

struct ContributionMonths: View {
    let days: [ContributionDay]
    let cell: CGFloat
    let gap: CGFloat

    var body: some View {
        let starts = monthStarts
        // The blank text keeps the row's height before the days have loaded.
        Text(verbatim: " ")
            .frame(maxWidth: .infinity)
            .overlay(alignment: .leading) {
                HStack(spacing: 0) {
                    ForEach(starts.indices, id: \.self) { index in
                        let isLast = index == starts.count - 1
                        let end = isLast ? (days.count + 6) / 7 : starts[index + 1].column
                        label(starts[index].date, isLast: isLast)
                            .frame(width: CGFloat(end - starts[index].column) * (cell + gap), alignment: .leading)
                    }
                }
            }
            .font(.caption)
            .foregroundStyle(Theme.textSecondary)
    }

    /// The short name ("Sep"). An older month with too few weeks showing to fit it is left blank;
    /// the newest is always named, as it has the card's padding to run into.
    private func label(_ date: Date, isLast: Bool) -> some View {
        ViewThatFits(in: .horizontal) {
            Text(date, format: .dateTime.month(.abbreviated)).fixedSize()
            if !isLast { Color.clear.frame(width: 0, height: 0) }
        }
    }

    /// The first column, then every column with the 1st of a month in it.
    private var monthStarts: [(column: Int, date: Date)] {
        days.enumerated().compactMap { index, day in
            // If the 1st falls inside the first column, that column belongs to the new month.
            if index == 0 { return days.prefix(7).dropFirst().contains(where: isFirstOfMonth) ? nil : (0, day.date) }
            return isFirstOfMonth(day) ? (index / 7, day.date) : nil
        }
    }

    private func isFirstOfMonth(_ day: ContributionDay) -> Bool {
        Calendar.current.component(.day, from: day.date) == 1
    }
}
