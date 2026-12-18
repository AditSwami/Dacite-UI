//
//  ContributionGrid.swift
//  Dacite-UI
//

import SwiftUI

struct ContributionGrid: View {
    let weeks: [[Int]]

    private let cell: CGFloat = 10
    private let gap: CGFloat = 3

    var body: some View {
        VStack(alignment: .trailing, spacing: 8) {
            HStack(alignment: .top, spacing: 4) {
                VStack(alignment: .leading, spacing: gap) {
                    ForEach(0..<7, id: \.self) { day in
                        Text(dayLabel(day))
                            .frame(height: cell)
                    }
                }
                .font(.system(size: 9))
                .foregroundStyle(Theme.textSecondary)
                .frame(width: 22, alignment: .leading)

                HStack(spacing: gap) {
                    ForEach(weeks.indices, id: \.self) { week in
                        VStack(spacing: gap) {
                            ForEach(weeks[week].indices, id: \.self) { day in
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Self.color(for: weeks[week][day]))
                                    .frame(width: cell, height: cell)
                            }
                        }
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Tasks completed over the last 5 months")

            HStack(spacing: 3) {
                Text("Less")
                ForEach(0..<5, id: \.self) { level in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Self.color(for: level))
                        .frame(width: cell, height: cell)
                }
                Text("More")
            }
            .font(.caption2)
            .foregroundStyle(Theme.textSecondary)
            .accessibilityHidden(true)
        }
        .padding(.vertical, 4)
    }

    private func dayLabel(_ day: Int) -> String {
        switch day {
        case 1: "Mon"
        case 3: "Wed"
        case 5: "Fri"
        default: ""
        }
    }

    static func color(for level: Int) -> Color {
        level == 0 ? Theme.raised : Theme.accent.opacity([0, 0.3, 0.55, 0.78, 1][level])
    }
}
