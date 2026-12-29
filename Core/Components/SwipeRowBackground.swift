//
//  SwipeRowBackground.swift
//  Dacite-UI
//
//  The card color behind a list row with swipe actions. Gives the row the same trailing corners it has at rest,
//  so they stay as they are while it's swiped: rounded where the card ends, square where it meets another row.
//

import SwiftUI

struct SwipeRowBackground: View {
    /// Matches the corners the system gives a list section.
    private static let radius: CGFloat = 26
    /// The row is at the top of its card.
    let isFirst: Bool
    /// The row is at the bottom of its card.
    let isLast: Bool

    var body: some View {
        UnevenRoundedRectangle(bottomTrailingRadius: isLast ? Self.radius : 0, topTrailingRadius: isFirst ? Self.radius : 0)
            .fill(Theme.surface)
    }
}
