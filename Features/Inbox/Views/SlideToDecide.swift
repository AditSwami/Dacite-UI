//
//  SlideToDecide.swift
//  Dacite-UI
//
//  A slide control like "slide to unlock" with the thumb in the middle: all the way right accepts, all the
//  way left dismisses. Letting go short of an end does nothing, so it's hard to do by accident.
//

import SwiftUI

struct SlideToDecide: View {
    let onChoose: (SwipeChoice) -> Void
    /// Back to the middle on release, and also when iOS cancels the gesture.
    @GestureState(resetTransaction: Transaction(animation: .spring)) private var drag: CGFloat = 0
    @ScaledMetric(relativeTo: .headline) private var scaledHeight: CGFloat = 68
    private static let maxHeight: CGFloat = 92
    private static let inset: CGFloat = 4
    /// How much of the way to an end counts as there.
    private static let reach: CGFloat = 0.9
    private static let grow: CGFloat = 0.6

    private var height: CGFloat { min(scaledHeight, Self.maxHeight) }
    private var thumb: CGFloat { height - 2 * Self.inset }

    var body: some View {
        GeometryReader { proxy in
            let travel = (proxy.size.width - thumb) / 2 - Self.inset
            let offset = min(max(drag, -travel), travel)
            let progress = offset / (travel * Self.reach)
            ZStack {
                Capsule().fill(Theme.surface)
                HStack(spacing: 0) {
                    end("Dismiss", "xmark", color: Theme.badText)
                    Color.clear.frame(width: thumb)
                    end("Accept", "checkmark", color: Theme.accentText)
                }
                handle(progress: progress)
                    .offset(x: offset)
                    .gesture(slide(travel: travel))
            }
            .sensoryFeedback(.impact, trigger: Self.choice(at: drag, travel: travel)) { _, new in new != nil }
        }
        .frame(height: height)
        // VoiceOver and Switch Control get two plain buttons instead of the slide.
        .accessibilityRepresentation {
            HStack {
                Button("Dismiss") { onChoose(.dismiss) }
                Button("Accept") { onChoose(.accept) }
            }
        }
    }

    private func end(_ title: String, _ systemImage: String, color: Color) -> some View {
        ViewThatFits(in: .horizontal) {
            Label(title, systemImage: systemImage).lineLimit(1)
            Image(systemName: systemImage)
        }
        .font(.headline)
        .foregroundStyle(color)
        .frame(maxWidth: .infinity)
    }

    private func handle(progress: CGFloat) -> some View {
        let amount = min(abs(progress), 1)
        let icon = progress == 0 ? "chevron.left.chevron.right" : progress > 0 ? "checkmark" : "xmark"
        return Circle()
            .fill(progress == 0 ? Theme.raised : progress > 0 ? Theme.accent : Theme.bad)
            .frame(width: thumb, height: thumb)
            .overlay {
                Image(systemName: icon)
                    .font(.title3.weight(.bold))
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)   // stays inside the thumb
                    .foregroundStyle(progress == 0 ? Theme.textPrimary : progress > 0 ? Theme.onAccent : Theme.onBad)
                    .scaleEffect(1 + amount * Self.grow)
            }
            .contentShape(.circle)
    }

    private func slide(travel: CGFloat) -> some Gesture {
        DragGesture()
            .updating($drag) { value, drag, _ in drag = value.translation.width }
            .onEnded { value in
                if let choice = Self.choice(at: value.translation.width, travel: travel) { onChoose(choice) }
            }
    }

    /// What letting go here would do.
    private static func choice(at drag: CGFloat, travel: CGFloat) -> SwipeChoice? {
        if drag >= travel * reach { return .accept }
        if drag <= -travel * reach { return .dismiss }
        return nil
    }
}
