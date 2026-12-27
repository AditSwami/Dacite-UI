//
//  SwipeRowBackground.swift
//  Dacite-UI
//
//  The card color behind a list row with swipe actions. Rounds the trailing corners while the row is swiped;
//  the system only does that for its own row color.
//

import SwiftUI

struct SwipeRowBackground: View {
    /// Matches the corners the system gives a list section.
    private static let radius: CGFloat = 26
    /// A resting row starts at least 16 points from the screen's edge, so one closer than this is being swiped.
    private static let restingEdge: CGFloat = 15
    @State private var isSwiped = false

    var body: some View {
        let radius = isSwiped ? Self.radius : 0
        UnevenRoundedRectangle(bottomTrailingRadius: radius, topTrailingRadius: radius)
            .fill(Theme.surface)
            // Rounds at once, but squares off only after the row has slid back into place.
            .animation(isSwiped ? nil : .easeOut(duration: 0.15).delay(0.4), value: isSwiped)
            .onGeometryChange(for: Bool.self) { $0.frame(in: .global).minX < Self.restingEdge } action: { isSwiped = $0 }
    }
}
