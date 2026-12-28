//
//  InfoTile.swift
//  Dacite-UI
//
//  A small capsule with an icon and one short fact (a due date, a goal, a clash), styled like
//  Mail's category tabs: tinted label on a soft fill of the same color.
//

import SwiftUI

struct InfoTile: View {
    let systemImage: String
    /// Leave it out for a tile with only an icon, and give that tile an accessibilityLabel.
    var text: String? = nil
    var tint: Color = Theme.textSecondary
    /// A set width, whatever the text's length; the tile only gets narrower if the row runs out of room.
    /// Leave it out to fit the text.
    var width: CGFloat? = nil

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: systemImage)
                .symbolVariant(.fill)
            if let text {
                Text(text)
                    .lineLimit(1)
            }
        }
        .font(.footnote.weight(.semibold))
        .foregroundStyle(tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .frame(minWidth: width == nil ? nil : 0, maxWidth: width, alignment: .leading)
        .background(tint.opacity(0.16), in: .capsule)
        .fixedSize(horizontal: false, vertical: true)   // long text ends in "…" instead of running off the row
    }
}
