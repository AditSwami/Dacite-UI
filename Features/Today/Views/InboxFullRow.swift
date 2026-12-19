//
//  InboxFullRow.swift
//  Dacite-UI
//
//  Shortcut to the Inbox tab. Today shows it only once the inbox is full.
//

import SwiftUI

struct InboxFullRow: View {
    @Environment(InboxStore.self) private var inbox
    @Environment(AppRouter.self) private var router

    var body: some View {
        Button {
            router.tab = .inbox
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "tray.full.fill")
                    .foregroundStyle(Theme.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Inbox is full")
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .accessibilityHint("Opens the Inbox tab")
    }

    private var subtitle: String {
        let shown = "\(inbox.visible.count) suggestions to review"
        return inbox.queuedCount > 0 ? "\(shown) · \(inbox.queuedCount) waiting" : shown
    }
}
