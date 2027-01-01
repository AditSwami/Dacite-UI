//
//  SwipeMark.swift
//  Dacite-UI
//
//  The checkmark or cross that grows while a card is dragged.
//

import SwiftUI

struct SwipeMark: View {
    /// 1 is far enough to accept, -1 far enough to dismiss.
    let progress: CGFloat

    var body: some View {
        let amount = min(abs(progress), 1)
        Image(systemName: progress > 0 ? "checkmark.circle.fill" : "xmark.circle.fill")
            .font(.largeTitle)
            .imageScale(.large)
            .foregroundStyle(progress > 0 ? Theme.accent : Theme.bad)
            .background(Theme.background, in: .circle)
            .scaleEffect(0.8 + amount)
            .opacity(amount)
            .accessibilityHidden(true)
    }
}
