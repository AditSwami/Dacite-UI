//
//  DeckCard.swift
//  Dacite-UI
//
//  A card in the deck. The top one follows the finger: right accepts, left dismisses, up is later.
//  Cards behind peek out below, and one that was sent flies off.
//

import SwiftUI

struct DeckCard: View {
    let item: InboxItem
    let goalName: String?
    /// 0 is the top card.
    let depth: Int
    /// Set while the server is being told.
    let sent: SwipeChoice?
    let onChoose: (SwipeChoice) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Back to zero on release, and also when iOS cancels the gesture.
    @GestureState(resetTransaction: Transaction(animation: .spring)) private var drag = CGSize.zero
    private static let threshold: CGFloat = 110
    private static let peek: CGFloat = 28
    private static let shrink: CGFloat = 0.05
    private static let flight: CGFloat = 700
    private static let behind = 2

    private var isTop: Bool { depth == 0 && sent == nil }

    var body: some View {
        let step = CGFloat(min(depth, Self.behind))
        SuggestionCard(item: item, goalName: goalName)
            .overlay { SwipeMark(progress: drag.width / Self.threshold) }
            .scaleEffect(1 - step * Self.shrink)
            .offset(y: step * Self.peek)
            .offset(position)
            .rotationEffect(.degrees(reduceMotion ? 0 : position.width / 25), anchor: .bottom)
            .opacity(sent != nil || depth > Self.behind ? 0 : 1)
            .gesture(swipe, isEnabled: isTop)
            .allowsHitTesting(isTop)
            .sensoryFeedback(.impact, trigger: Self.choice(for: drag)) { _, new in new != nil }
            .accessibilityElement(children: .combine)
            .accessibilityHidden(!isTop)
            .accessibilityActions {
                Button("Accept") { onChoose(.accept) }
                Button("Dismiss") { onChoose(.dismiss) }
                Button("Later") { onChoose(.later) }
            }
    }

    private var position: CGSize {
        switch sent {
        case .accept where !reduceMotion: CGSize(width: Self.flight, height: 0)
        case .dismiss where !reduceMotion: CGSize(width: -Self.flight, height: 0)
        default: drag
        }
    }

    private var swipe: some Gesture {
        DragGesture()
            .updating($drag) { value, drag, _ in drag = value.translation }
            .onEnded { value in
                if let choice = Self.choice(for: value.translation) { onChoose(choice) }
            }
    }

    /// What letting go here would do.
    private static func choice(for drag: CGSize) -> SwipeChoice? {
        if -drag.height > threshold, -drag.height > abs(drag.width) { return .later }
        if drag.width > threshold { return .accept }
        if drag.width < -threshold { return .dismiss }
        return nil
    }
}
