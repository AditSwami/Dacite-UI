//
//  PreviewRow.swift
//  Dacite-UI
//
//  A row laid out like a message in Mail: bold title with an optional date and a chevron, then a
//  two-line preview, then small tiles. Shared by the Inbox and the Queue.
//

import SwiftUI

struct PreviewRow<Tiles: View>: View {
    let title: String
    let description: String
    /// Shown top right, before the chevron.
    var date: String? = nil
    @ViewBuilder let tiles: Tiles

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                Spacer(minLength: 8)
                if let date {
                    Text(date)
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                        .layoutPriority(1)   // a long title is cut short, never the date
                }
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.textTertiary)
                    .accessibilityHidden(true)
            }
            if !description.isEmpty {
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(2)
            }
            HStack(spacing: 6) { tiles }
                .padding(.top, 6)
        }
    }
}
