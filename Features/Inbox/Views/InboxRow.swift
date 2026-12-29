//
//  InboxRow.swift
//  Dacite-UI
//
//  One suggestion: title, a one-line description ("…" when longer), due-date and goal tiles, and a clash warning.
//

import SwiftUI

struct InboxRow: View {
    let item: InboxItem
    let clashes: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.title)
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)
            Text(item.detail)
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(1)
            // Side by side when they fit; the warning drops to its own line when they don't.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) { tiles; clash }
                VStack(alignment: .leading, spacing: 6) { tiles; clash }
            }
            .padding(.top, 4)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    private var tiles: some View {
        HStack(spacing: 6) {
            InfoTile(systemImage: "calendar", text: DueDateText.string(for: item.due))
            InfoTile(systemImage: "target", text: item.goalName, tint: Theme.accentText)
        }
    }

    @ViewBuilder private var clash: some View {
        if clashes > 0 {
            InfoTile(systemImage: "exclamationmark.triangle",
                     text: "Clashes with \(clashes) \(clashes == 1 ? "task" : "tasks")",
                     tint: Theme.badText)
        }
    }
}
