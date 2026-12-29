//
//  CompletedTaskRow.swift
//  Dacite-UI
//
//  One finished task on a compact line: its title, the day it was done and its id.
//

import SwiftUI

struct CompletedTaskRow: View {
    let task: CompletedTask

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "checkmark")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .accessibilityHidden(true)
            Text(task.title)
                .font(.subheadline)
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 8) {
                Text(task.completedAt, format: .dateTime.weekday(.abbreviated))
                Text(verbatim: "#\(task.id)")   // verbatim, so no thousands separator
                    .monospacedDigit()
            }
            .font(.footnote)
            .foregroundStyle(Theme.textSecondary)
            .lineLimit(1)
            .fixedSize()
        }
        .accessibilityElement(children: .combine)
    }
}
