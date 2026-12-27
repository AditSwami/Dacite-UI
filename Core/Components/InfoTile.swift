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
    let text: String
    var tint: Color = Theme.textSecondary

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: systemImage)
                .symbolVariant(.fill)
            Text(text)
                .lineLimit(1)
        }
        .font(.footnote.weight(.semibold))
        .foregroundStyle(tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(tint.opacity(0.16), in: .capsule)
        .fixedSize(horizontal: false, vertical: true)   // long text ends in "…" instead of running off the row
    }
}
