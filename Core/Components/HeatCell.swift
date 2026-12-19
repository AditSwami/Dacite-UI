//
//  HeatCell.swift
//  Dacite-UI
//
//  One square of a heat map, shaded by activity level 0–4. Used by the grid and its legend.
//

import SwiftUI

struct HeatCell: View {
    let level: Int
    var size: CGFloat = 11
    var isHighlighted = false

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.25)
            .fill(Self.color(for: level))
            .frame(width: size, height: size)
            .overlay {
                if isHighlighted {
                    RoundedRectangle(cornerRadius: size * 0.25)
                        .strokeBorder(Theme.accentText, lineWidth: 1.5)
                }
            }
    }

    /// Level 0 is an empty cell; 1–4 are increasingly solid accent.
    static func color(for level: Int) -> Color {
        guard level > 0 else { return Theme.raised }
        return Theme.accent.opacity([0.3, 0.55, 0.78, 1][min(level, 4) - 1])
    }
}
