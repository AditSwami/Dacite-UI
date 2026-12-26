//
//  TaskTitle.swift
//  Dacite-UI
//
//  A task's title in a row. A line is drawn through it when the task is marked done, and drawn back on undo.
//

import SwiftUI

struct TaskTitle: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let title: String
    let isDone: Bool

    var body: some View {
        Text(title)
            .foregroundStyle(isDone ? Theme.textSecondary : Theme.textPrimary)
            .textRenderer(StrikeRenderer(progress: isDone ? 1 : 0))
            .animation(reduceMotion ? nil : .easeOut(duration: 0.4), value: isDone)
    }
}
