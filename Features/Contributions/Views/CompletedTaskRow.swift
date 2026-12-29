//
//  CompletedTaskRow.swift
//  Dacite-UI
//
//  One finished task: its title, the day it was done and its id.
//

import SwiftUI

struct CompletedTaskRow: View {
    let task: CompletedTask

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title3)
                .foregroundStyle(Theme.accent)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)
                Text(task.completedAt, format: .dateTime.weekday(.wide))
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(verbatim: "#\(task.id)")   // verbatim, so no thousands separator
                .font(.footnote)
                .monospacedDigit()
                .foregroundStyle(Theme.textSecondary)
        }
        .accessibilityElement(children: .combine)
    }
}
