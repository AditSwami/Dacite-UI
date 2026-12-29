//
//  InboxRow.swift
//  Dacite-UI
//
//  One suggestion, laid out like a message in Mail: bold title with the date it arrived and a chevron, then a
//  two-line preview. Read ones are dulled, like in Gmail.
//  Small tiles below show the goal, the due date, and an exclamation mark if other tasks clash.
//

import SwiftUI

struct InboxRow: View {
    let item: InboxItem
    /// Nil while the goal isn't loaded.
    let goalName: String?
    let clashes: Int
    /// The same for every goal, so a long name can't push out the other tiles. Grows with the text size.
    @ScaledMetric(relativeTo: .footnote) private var goalTileWidth: CGFloat = 120
    /// How strongly a message that has been read shows; unread ones are at full strength.
    private let readOpacity = 0.55

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(item.title)
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                Spacer(minLength: 8)
                Text(ReceivedDateText.string(for: item.createdAt))
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
                    .layoutPriority(1)   // a long title is cut short, never the date
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.textTertiary)
                    .accessibilityHidden(true)
            }
            Text(item.description)
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(2)
            tiles
                .padding(.top, 6)
        }
        .opacity(item.isUnread ? 1 : readOpacity)
        .accessibilityElement(children: .combine)
        .accessibilityValue(item.isUnread ? "Unread" : "")
    }

    private var tiles: some View {
        HStack(spacing: 6) {
            if let goalName {
                InfoTile(systemImage: "target", text: goalName, tint: Theme.accentText, width: goalTileWidth)
            }
            InfoTile(systemImage: "calendar", text: DueDateText.string(for: item.deadline))
                .layoutPriority(1)   // a long goal name is cut short, never the date
            if clashes > 0 {
                InfoTile(systemImage: "exclamationmark.triangle", tint: Theme.badText)
                    .layoutPriority(1)
                    .accessibilityLabel("Clashes with \(clashes) \(clashes == 1 ? "task" : "tasks")")
            }
        }
    }
}
