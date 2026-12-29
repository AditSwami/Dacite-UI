//
//  StrikeRenderer.swift
//  Dacite-UI
//
//  Draws text with a line through it that can be animated: it runs along each line of text in turn.
//

import SwiftUI

struct StrikeRenderer: TextRenderer {
    /// How much of the text is struck through, 0 to 1.
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func draw(layout: Text.Layout, in context: inout GraphicsContext) {
        for line in layout { context.draw(line) }

        var remaining = progress * layout.reduce(0) { $0 + width(of: $1, in: layout) }
        for line in layout where remaining > 0 {
            let bounds = line.typographicBounds
            let width = width(of: line, in: layout)
            let y = bounds.origin.y - bounds.ascent * 0.3   // the middle of the lowercase letters
            var strike = Path()
            strike.move(to: CGPoint(x: bounds.origin.x, y: y))
            strike.addLine(to: CGPoint(x: bounds.origin.x + min(remaining, width), y: y))
            context.stroke(strike, with: .color(Theme.textSecondary), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            remaining -= width
        }
    }

    /// A line's width without the space it wrapped at, so the strike stops at the last word.
    private func width(of line: Text.Layout.Line, in layout: Text.Layout) -> CGFloat {
        let full = line.typographicBounds.width
        guard line != layout.last, let space = line.last?.last else { return full }
        return full - space.typographicBounds.width
    }
}
