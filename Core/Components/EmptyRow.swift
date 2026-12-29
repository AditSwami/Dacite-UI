//
//  EmptyRow.swift
//  Dacite-UI
//
//  The row a list section shows when it has nothing in it: "You don't have any goals yet."
//  Shared by every feature; pass what the section lists (plural) and an icon.
//

import SwiftUI

struct EmptyRow: View {
    /// What the section lists, plural and lowercase: "goals", "tasks", "suggestions".
    let items: String
    let systemImage: String
    /// Optional second line, e.g. what will make something show up here.
    var hint: String? = nil

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(Theme.textTertiary)
                .frame(minWidth: 28, minHeight: 44)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text("You don’t have any \(items) yet.")
                    .foregroundStyle(Theme.textSecondary)
                if let hint {
                    Text(hint)
                        .font(.subheadline)
                        .foregroundStyle(Theme.textTertiary)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}
